// Licensed under the MIT license.
using System;
using System.Globalization;
using System.Text.Json;

namespace Snap.Hutao.Remastered.Service.Calendar;

// Shared by the bootstrapping executable and Settings. Never consult Latest for MD3.
internal static class Md3Feed
{
    internal const string Url = "https://api.github.com/repositories/1508607949/releases?per_page=50";
    private const string Page = "https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/";

    internal static Version? Newest(JsonElement releases)
    {
        Version? best = null;
        if (releases.ValueKind == JsonValueKind.Array)
        {
            foreach (JsonElement release in releases.EnumerateArray())
            {
                if (Read(release) is Version candidate && (best is null || candidate > best))
                {
                    best = candidate;
                }
            }
        }
        return best;
    }

    internal static Version? Read(JsonElement item)
    {
        if (Field(item, "draft").ValueKind != JsonValueKind.False ||
            Field(item, "prerelease").ValueKind != JsonValueKind.False ||
            Text(item, "tag_name") is not string tag || tag.Length != 15 ||
            !tag.StartsWith("v2.0.2", StringComparison.Ordinal) ||
            !Version.TryParse(tag.AsSpan(1), out Version? version) || tag != $"v{version}" ||
            version.Build is < 200 or > 299 || version.Revision < 0 ||
            !DateOnly.TryParseExact(tag[^6..], "yyMMdd", CultureInfo.InvariantCulture, DateTimeStyles.None, out _) ||
            Text(item, "html_url") != Page + tag ||
            Field(item, "assets") is not { ValueKind: JsonValueKind.Array } assets)
        {
            return null;
        }

        string name = $"Snap.Hutao.Remastered-{version}-Portable-Full-win-x64.zip";
        bool full = false;
        bool sums = false;
        foreach (JsonElement asset in assets.EnumerateArray())
        {
            if (Text(asset, "state") == "uploaded" && Field(asset, "size") is { ValueKind: JsonValueKind.Number } size &&
                size.TryGetInt64(out long bytes) && bytes > 0)
            {
                full |= Text(asset, "name") == name;
                sums |= Text(asset, "name") == "SHA256SUMS.txt";
            }
        }
        return full && sums ? version : null;
    }

    private static JsonElement Field(JsonElement obj, string key)
        => obj.ValueKind == JsonValueKind.Object && obj.TryGetProperty(key, out JsonElement value) ? value : default;

    private static string? Text(JsonElement obj, string key)
        => Field(obj, key) is { ValueKind: JsonValueKind.String } value ? value.GetString() : null;
}
