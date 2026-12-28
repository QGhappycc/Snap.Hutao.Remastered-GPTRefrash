// Licensed under the MIT license.

using Snap.Hutao.Remastered.Service.Hutao;
using Snap.Hutao.Remastered.Web.Hutao.GachaLog;
using Snap.Hutao.Remastered.Web.Hutao.SpiralAbyss;
using System;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Text.Json;
using System.Threading;
using System.Threading.Tasks;

namespace Snap.Hutao.Remastered.Service.Calendar;

internal sealed partial class PublicFeedClient
{
    // Only aggregate reads are allowed here. In particular, no Homa endpoint
    // factory, cookie container, bearer token, account, or player UID is involved.
    private const string StatisticsOrigin = Web.Endpoint.Hutao.PublicServiceRoutes.Api + "/";
    private const int MaxReportBytes = 5 * MaximumBytes;

    internal async Task<PublicReport<AbyssSample>> GetAbyssAsync(string cacheRoot, bool last, bool refresh, CancellationToken token)
    {
        int season = PublicStatistics.Season(clock.GetUtcNow()) - (last ? 1 : 0);
        PublicReport<AbyssSample> report = await ReportAsync(cacheRoot, $"abyss-{season}", refresh, LoadAsync,
            root => PublicStatistics.ReadAbyss(root, season, clock.GetUtcNow()), data => data.Partial, token).ConfigureAwait(false);

        // A rollover during the request can make untimestamped lists belong to
        // a different season. Never present those lists against an old summary.
        return Current() ? report : new(null);

        bool Current() => season == PublicStatistics.Season(clock.GetUtcNow()) - (last ? 1 : 0);

        async Task<byte[]?> LoadAsync()
        {
            JsonElement summary = await AggregateAsync($"Statistics/Overview?Last={last}", token).ConfigureAwait(false);
            Overview? overview = PublicStatistics.ReadSummary(summary, season, clock.GetUtcNow());
            if (overview is null || !Current())
            {
                return null;
            }

            using MemoryStream buffer = new();
            using Utf8JsonWriter writer = new(buffer);
            writer.WriteStartObject();
            writer.WritePropertyName("summary");
            summary.WriteTo(writer);
            if (overview.SpiralAbyssTotal > 0)
            {
                // These endpoints lack a season ID. Cache the set together with
                // the verified summary, never as mixable Current / Last entries.
                string[] names = ["usage", "appearance", "holding", "teams"];
                string[] paths = ["Avatar/UtilizationRate", "Avatar/AttendanceRate", "Avatar/HoldingRate", "Team/Combination"];
                JsonElement[] data = await Task.WhenAll(paths.Select(path =>
                    AggregateAsync($"Statistics/{path}?Last={last}", token))).ConfigureAwait(false);
                for (int i = 0; i < names.Length; i++)
                {
                    if (data[i].ValueKind == JsonValueKind.Array)
                    {
                        writer.WritePropertyName(names[i]);
                        data[i].WriteTo(writer);
                    }
                }
            }

            writer.WriteEndObject();
            writer.Flush();
            return Current() ? buffer.ToArray() : null;
        }
    }

    internal async Task<PublicReport<TheaterSample>> GetTheaterAsync(string cacheRoot, bool last, bool refresh, CancellationToken token)
    {
        int season = PublicStatistics.Season(clock.GetUtcNow(), true) - (last ? 1 : 0);
        PublicReport<TheaterSample> report = await ReportAsync(cacheRoot, $"theater-{season}", refresh, LoadAsync,
            data => PublicStatistics.ReadTheater(data, season, clock.GetUtcNow()), _ => false, token).ConfigureAwait(false);
        return season == PublicStatistics.Season(clock.GetUtcNow(), true) - (last ? 1 : 0) ? report : new(null);

        async Task<byte[]?> LoadAsync()
        {
            JsonElement data = await AggregateAsync($"RoleCombat/Statistics?Last={last}", token).ConfigureAwait(false);
            return data.ValueKind == JsonValueKind.Object ? System.Text.Encoding.UTF8.GetBytes(data.GetRawText()) : null;
        }
    }

    // This response has no banner ID. Never cache and relabel it after a banner change.
    internal async Task<GachaEventStatistics?> GetWishStatisticsAsync(CancellationToken token)
    {
        JsonElement data = await AggregateAsync("GachaLog/Statistics/CurrentEventStatistics", token).ConfigureAwait(false);
        return PublicStatistics.ReadWishes(data);
    }

    private async Task<JsonElement> AggregateAsync(string endpoint, CancellationToken token)
    {
        try
        {
            using HttpResponseMessage response = await client.GetAsync(StatisticsOrigin + endpoint, token).ConfigureAwait(false);
            response.EnsureSuccessStatusCode();
            byte[] bytes = await response.Content.ReadAsByteArrayAsync(token).ConfigureAwait(false);
            using JsonDocument document = JsonDocument.Parse(bytes, new JsonDocumentOptions { MaxDepth = 16 });
            return PublicStatistics.Payload(document.RootElement).Clone();
        }
        catch (Exception ex) when (ex is HttpRequestException or IOException or JsonException or OperationCanceledException)
        {
            token.ThrowIfCancellationRequested();
            return default;
        }
    }

    private async Task<PublicReport<T>> ReportAsync<T>(string cacheRoot, string name, bool refresh,
        Func<Task<byte[]?>> load, Func<JsonElement, T?> parse, Func<T, bool> partial, CancellationToken token) where T : class
    {
        token.ThrowIfCancellationRequested();
        string path = Path.Combine(cacheRoot, "PublicStatistics", name + ".json");
        T? previous = null;
        try
        {
            FileInfo file = new(path);
            if (file.Exists && file.Length is > 0 and <= MaxReportBytes && !file.Attributes.HasFlag(FileAttributes.ReparsePoint))
            {
                TimeSpan age = clock.GetUtcNow().UtcDateTime - file.LastWriteTimeUtc;
                if (age >= TimeSpan.Zero && age <= TimeSpan.FromHours(48))
                {
                    using FileStream stream = file.OpenRead();
                    byte[] bytes = new byte[file.Length];
                    await stream.ReadExactlyAsync(bytes, token).ConfigureAwait(false);
                    previous = Parse(bytes);
                    if (!refresh && previous is not null && age < TimeSpan.FromMinutes(20))
                    {
                        return new(previous, true);
                    }
                }
            }
        }
        catch (Exception ex) when (ex is IOException or JsonException or UnauthorizedAccessException)
        {
            // Retry a corrupt or interrupted cache read via the public endpoint.
        }

        byte[]? raw = await load().ConfigureAwait(false);
        token.ThrowIfCancellationRequested();
        if (raw is { Length: > 0 and <= MaxReportBytes } && Parse(raw) is { } result)
        {
            if (!partial(result))
            {
                await SaveAsync(path, raw, token).ConfigureAwait(false);
                return new(result);
            }

            // A partial response should not evict a complete same-season report.
            if (previous is null)
            {
                return new(result);
            }
        }

        return new(previous, previous is not null);

        T? Parse(byte[] bytes)
        {
            using JsonDocument document = JsonDocument.Parse(bytes, new JsonDocumentOptions { MaxDepth = 20 });
            return parse(document.RootElement);
        }
    }
}
