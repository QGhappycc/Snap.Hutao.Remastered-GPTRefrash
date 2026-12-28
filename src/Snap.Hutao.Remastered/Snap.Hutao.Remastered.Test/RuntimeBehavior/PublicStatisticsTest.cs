// Licensed under the MIT license.

using Snap.Hutao.Remastered.Service.Calendar;
using Snap.Hutao.Remastered.Service.Hutao;
using Snap.Hutao.Remastered.Web.Endpoint.Hutao;
using Snap.Hutao.Remastered.Web.Hutao.SpiralAbyss;
using System.IO;
using System.Net;
using System.Net.Http;

namespace Snap.Hutao.Remastered.Test.RuntimeBehavior;

[TestClass]
public sealed class PublicStatisticsTest
{
    private const string Summary = """
        {"ScheduleId":126,"RecordTotal":7,"SpiralAbyssTotal":6,"SpiralAbyssFullStar":2,"SpiralAbyssPassed":4,
         "SpiralAbyssStarTotal":167,"SpiralAbyssBattleTotal":79,"Timestamp":1798430700037}
        """;
    private const string Previous = """
        {"ScheduleId":125,"RecordTotal":0,"SpiralAbyssTotal":0,"SpiralAbyssFullStar":0,"SpiralAbyssPassed":0,
         "SpiralAbyssStarTotal":0,"SpiralAbyssBattleTotal":0,"Timestamp":0}
        """;
    private const string Ranks = """
        [{"Floor":12,"Ranks":[]},{"Floor":11,"Ranks":[{"Item":10000003,"Rate":0.5},{"Item":10000005,"Rate":1},
         {"Item":10000006,"Rate":1.2},{"Item":0,"Rate":1},{"Item":10000003,"Rate":0.1}]}]
        """;
    private const string Holding = """
        [{"AvatarId":10000003,"HoldingRate":0.75,"Constellations":[{"Item":1,"Rate":0.2},{"Item":0,"Rate":0.8},
         {"Item":2,"Rate":0},{"Item":3,"Rate":0},{"Item":4,"Rate":0},{"Item":5,"Rate":0},{"Item":6,"Rate":0}]},
         {"AvatarId":10000006,"HoldingRate":0.3,"Constellations":[]}]
        """;
    private const string Teams = """
        [{"Floor":12,"Up":[],"Down":[]},{"Floor":11,"Up":[{"Item":"10000003,10000005","Rate":3},
         {"Item":"10000003,10000003","Rate":1},{"Item":"10000003,10000004,10000005,10000006,10000007","Rate":3}],
         "Down":[{"Item":"10000005,bad","Rate":8},{"Item":"10000007","Rate":-1}]}]
        """;
    private static readonly DateTimeOffset Now = new(2026, 12, 28, 12, 0, 0, TimeSpan.FromHours(8));

    [TestMethod]
    public void PublicStatisticsFollowsServerResetAcrossYearBoundary()
    {
        DateTimeOffset reset = new(2026, 12, 15, 20, 0, 0, TimeSpan.Zero);
        Assert.AreEqual(125, PublicStatistics.Season(reset.AddTicks(-1)));
        Assert.AreEqual(126, PublicStatistics.Season(reset.ToOffset(TimeSpan.FromHours(-5))));
        Assert.AreEqual(127, PublicStatistics.Season(reset.AddMonths(1)));
        DateTimeOffset theater = new(2026, 12, 31, 20, 0, 0, TimeSpan.Zero);
        Assert.AreEqual(32, PublicStatistics.Season(theater.AddTicks(-1), true));
        Assert.AreEqual(33, PublicStatistics.Season(theater, true));
    }

    [TestMethod]
    public void PublicStatisticsRejectsWrongSeasonInvalidCountersAndBusinessErrors()
    {
        Assert.IsNull(PublicStatistics.ReadSummary(Json(Summary), 125, Now));
        Assert.IsNull(PublicStatistics.ReadSummary(Json(Summary.Replace(":167", ":230")), 126, Now));
        Assert.IsNull(PublicStatistics.ReadSummary(Json(Summary.Replace(":167", ":-1")), 126, Now));
        Assert.IsNull(PublicStatistics.ReadSummary(Json(Summary.Replace("1798430700037", "2147483647999")), 126, Now));
        Assert.IsNull(PublicStatistics.ReadSummary(Json("{}"), 126, Now));
        foreach (string body in new[] { """{"retcode":10,"data":{}}""", """{"code":10,"retcode":0,"data":{}}""", """{"data":{}}""", "null" })
        {
            Assert.AreEqual(JsonValueKind.Undefined, PublicStatistics.Payload(Json(body)).ValueKind);
        }

        Overview? empty = PublicStatistics.ReadSummary(Json(Previous), 125, Now);
        Assert.IsNotNull(empty);
        Assert.AreEqual("—", empty.SpiralAbyssStarAverage);
        Assert.AreEqual("—", empty.SpiralAbyssFullStarPercent);
        Assert.AreEqual("—", empty.SpiralAbyssPassedPercent);
        Assert.AreEqual("—", empty.SpiralAbyssBattleAverage);
        Assert.AreEqual("—", empty.RefreshTime);
    }

    [TestMethod]
    public async Task PublicStatisticsUsesAnonymousAggregateReadsAndClearsInvalidRows()
    {
        using Folder folder = new();
        Handler handler = new();
        using PublicFeedClient client = new(handler, new Clock());
        PublicReport<AbyssSample> result = await client.GetAbyssAsync(folder.Path, false, false, default);
        Assert.IsFalse(result.Cached);
        Assert.IsNotNull(result.Data);
        Assert.IsFalse(result.Data.Partial);
        Assert.AreEqual(5, handler.Calls.Count);
        Assert.AreEqual(6, result.Data.Summary.SpiralAbyssTotal);
        Assert.AreEqual(7, result.Data.Summary.RecordTotal);
        Assert.AreEqual(11, result.Data.Usage.Single().Floor);
        Assert.AreEqual(2, result.Data.Usage.Single().Rates.Count);
        Assert.AreEqual(0.5, result.Data.Usage.Single().Rates[10000003]);
        Assert.AreEqual(0.25, result.Data.Appearance.Single().Rates[10000003]);
        Assert.AreEqual(0.8, result.Data.Owners.Single().Value.Constellations[0]);
        Assert.AreEqual(0.2, result.Data.Owners.Single().Value.Constellations[1]);
        Assert.AreEqual(3, result.Data.Teams.Single().First.Single().Count);
        Assert.AreEqual(0, result.Data.Teams.Single().Second.Count);
        Assert.IsTrue(handler.Calls.All(uri => uri.Query == "?Last=False"));

        PublicReport<AbyssSample> last = await client.GetAbyssAsync(folder.Path, true, false, default);
        Assert.AreEqual(0, last.Data?.Summary.SpiralAbyssTotal);
        Assert.AreEqual(0, last.Data?.Usage.Count);
        Assert.AreEqual(6, handler.Calls.Count);
        Assert.AreEqual("?Last=True", handler.Calls.Last().Query);
    }

    [TestMethod]
    public async Task PublicStatisticsRetainsCompleteSnapshotsAndRetriesTransientFailures()
    {
        using Folder folder = new();
        Handler handler = new() { Fail = "HoldingRate" };
        Clock clock = new();
        using PublicFeedClient client = new(handler, clock);
        PublicReport<AbyssSample> partial = await client.GetAbyssAsync(folder.Path, false, false, default);
        Assert.IsTrue(partial.Data!.Partial);
        Assert.AreEqual(1, partial.Data.Teams.Count);
        Assert.IsFalse(File.Exists(folder.Abyss));
        handler.Fail = null;
        Assert.IsFalse((await client.GetAbyssAsync(folder.Path, false, false, default)).Data!.Partial);
        Assert.IsTrue(File.Exists(folder.Abyss));
        File.SetLastWriteTimeUtc(folder.Abyss, Now.UtcDateTime);
        Assert.IsTrue((await client.GetAbyssAsync(folder.Path, false, false, default)).Cached);
        Assert.AreEqual(10, handler.Calls.Count);
        handler.Fail = "Combination";
        PublicReport<AbyssSample> cached = await client.GetAbyssAsync(folder.Path, false, true, default);
        Assert.IsTrue(cached.Cached);
        Assert.IsFalse(cached.Data!.Partial);
        handler.Fail = "Overview";
        clock.Value = Now.AddHours(47);
        Assert.IsTrue((await client.GetAbyssAsync(folder.Path, false, false, default)).Cached);
        clock.Value = Now.AddHours(49);
        Assert.IsNull((await client.GetAbyssAsync(folder.Path, false, false, default)).Data);
        clock.Value = Now;
        await File.WriteAllTextAsync(folder.Abyss, "bad JSON");
        Assert.IsNull((await client.GetAbyssAsync(folder.Path, false, true, default)).Data);
        handler.Fail = null;
        Assert.IsNotNull((await client.GetAbyssAsync(folder.Path, false, false, default)).Data);
    }

    [TestMethod]
    public async Task PublicStatisticsRejectsAnOldSeasonDuringRolloverAndHonorsCancellation()
    {
        using Folder folder = new();
        Clock clock = new();
        Handler handler = new() { MidFlight = () => clock.Value = Now.AddMonths(1) };
        using PublicFeedClient client = new(handler, clock);
        Assert.IsNull((await client.GetAbyssAsync(folder.Path, false, false, default)).Data);
        Assert.IsFalse(File.Exists(folder.Abyss));
        Assert.IsNull((await client.GetAbyssAsync(folder.Path, false, false, default)).Data);
        using CancellationTokenSource cancel = new();
        cancel.Cancel();
        await Assert.ThrowsAsync<OperationCanceledException>(() => client.GetAbyssAsync(folder.Path, false, false, cancel.Token));
    }

    [TestMethod]
    public async Task PublicStatisticsDifferentiatesEmptyAndUnavailableTheaterAndWishes()
    {
        using Folder folder = new();
        Handler handler = new();
        using PublicFeedClient client = new(handler, new Clock());
        Assert.AreEqual(0, (await client.GetTheaterAsync(folder.Path, false, true, default)).Data?.Records);
        Assert.AreEqual(0, (await client.GetWishStatisticsAsync(default))?.AvatarEvent.Count);
        handler.Fail = "Statistics";
        Assert.IsNull((await client.GetTheaterAsync(folder.Path, true, true, default)).Data);
        Assert.IsNull(await client.GetWishStatisticsAsync(default));
        Assert.IsNull(PublicStatistics.ReadWishes(Json("{}")));
        var row = PublicStatistics.ReadWishes(Json("""
            {"Status":0,"PullsEnumerated":9,"AvatarEvent":[{"Item":10000005,"Count":6}],"AvatarEvent2":[],
             "WeaponEvent":[{"Item":12001,"Count":3}],"Chronicled":[]}
            """));
        Assert.AreEqual(3U, row!.WeaponEvent.Single().Count);
        var theater = PublicStatistics.ReadTheater(Json("""
            {"ScheduleId":32,"RecordTotal":2,"Timestamp":1798430700037,"BackupAvatarRates":[{"Item":10000003,"Rate":0.5}]}
            """), 32, Now);
        Assert.AreEqual(0.5, theater!.Rates[10000003]);
    }

    [TestMethod]
    public void PublicStatisticsAllowsOnlyStaticPngMirrorsAndRejectsOldHosts()
    {
        Assert.IsTrue(PublicServiceRoutes.Retired(new("https://homa.snaphutaorp.org/Statistics/Overview")));
        Assert.IsTrue(PublicServiceRoutes.Retired(new("https://api.HUTAORP.ORG./ip")));
        Assert.IsFalse(PublicServiceRoutes.Retired(new("https://hutaorp.org.example.com/path")));
        Assert.IsFalse(PublicServiceRoutes.Retired(new("https://www.mihoyo.com/?q=hutaorp.org")));
        string icon = "/static/raw/ItemIcon/UI_ItemIcon_106.png";
        Assert.IsTrue(PublicServiceRoutes.TryGetImageMirror(new(PublicServiceRoutes.Static + icon), out Uri mirror));
        Assert.AreEqual("https://htserver.wdg12.work" + icon, mirror.AbsoluteUri);
        foreach (string url in new[] { PublicServiceRoutes.Static + icon + "?uid=1", PublicServiceRoutes.Static + icon + "#1",
            PublicServiceRoutes.Static + "/static/raw/a/../b.png", PublicServiceRoutes.Static + "/static/raw/a/%2F.png",
            PublicServiceRoutes.Static + "/static/raw/a/1.dll", PublicServiceRoutes.Static + "/Passport/v2/Login",
            "https://old.example" + icon, "https://user@static-hutao.dakang233.com" + icon })
        {
            Assert.IsFalse(PublicServiceRoutes.TryGetImageMirror(new(url), out _), url);
        }
    }

    [TestMethod]
    public void PublicStatisticsOnlyAcceptsTrustedImagesAndKnownNumericIdentifiers()
    {
        const string sample = """
            {"retcode":0,"data":{"game_info_list":[{"game":{"biz":"hk4e_cn"},"backgrounds":[
              {"background":{"url":"https://launcher-webstatic.mihoyo.com/launcher-public/1.webp"}},
              {"background":{"url":"https://launcher-webstatic.mihoyo.com.example.org/launcher-public/2.png"}},
              {"background":{"url":"file:///C:/file.png"}},
              {"background":{"url":"https://launcher-webstatic.mihoyo.com/launcher-public/3.exe"}}]}]}}
            """;
        Assert.AreEqual(1, PublicFeedClient.ReadLauncher(Json(sample), 0).Count);
        Assert.AreEqual(0, PublicFeedClient.ReadBing(Json("""{"images":[{"url":"//evil.invalid/"}]}"""), 0).Count);
        Assert.AreEqual(1, PublicFeedClient.ReadBing(Json("""{"images":[{"url":"/th?id=OHR.Sample.jpg"}]}"""), 0).Count);
        Assert.AreEqual(77, PublicFeedClient.ReadIndex(Json("""{"retcode":0,"data":{"10000046":{"mys_strategy_id":77},"bad":{"mys_strategy_id":66}}}"""), 0).Single().Chinese);
        Assert.AreEqual(0.5, PublicFeedClient.ReadPairings(Json("""{"retcode":0,"data":[{"WeaponId":15401,"Avatars":[{"Item":10000003,"Rate":0.5}]}]}"""), false).Single().Avatars[10000003]);
    }

    [TestMethod]
    public void PublicServicesCheckOnlyTheStablePortableReleaseWithAnUploadedFullArchive()
    {
        const string release = """
            {"tag_name":"v0.2.12.261228","draft":false,"prerelease":false,"assets":[
             {"name":"Snap.Hutao.Remastered-0.2.12.261228-Portable-Full-win-x64.zip","state":"uploaded","size":123}]}
            """;
        Assert.AreEqual(new Version(0, 2, 12, 261228), PublicFeedClient.ReadPortableVersion(Json(release)));
        foreach (string invalid in new[] { "{}", "null", release.Replace("false", "true"), release.Replace("261228", "261232"),
            release.Replace("v0.2.", "v0.1."), release.Replace("uploaded", "processing"), release.Replace("Full", "Update"),
            release.Replace("123}", "0}"), release.Replace("261228", "26122") })
        {
            Assert.IsNull(PublicFeedClient.ReadPortableVersion(Json(invalid)));
        }
    }

    private static JsonElement Json(string value)
    {
        using JsonDocument document = JsonDocument.Parse(value);
        return document.RootElement.Clone();
    }

    private sealed class Clock : TimeProvider
    {
        public DateTimeOffset Value { get; set; } = Now;

        public override DateTimeOffset GetUtcNow() => Value;
    }

    private sealed class Folder : IDisposable
    {
        public string Path { get; } = Directory.CreateTempSubdirectory().FullName;

        public string Abyss => System.IO.Path.Combine(Path, "PublicStatistics", "abyss-126.json");

        public void Dispose() => Directory.Delete(Path, true);
    }

    private sealed class Handler : HttpMessageHandler
    {
        public List<Uri> Calls { get; } = [];

        public string? Fail { get; set; }

        public Action? MidFlight { get; init; }

        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            Assert.AreEqual(HttpMethod.Get, request.Method);
            Assert.IsNull(request.Content);
            Assert.IsFalse(request.Headers.Any());
            Uri uri = request.RequestUri!;
            Assert.AreEqual(PublicServiceRoutes.Api, uri.GetLeftPart(UriPartial.Authority));
            Calls.Add(uri);
            if (Fail is not null && uri.AbsolutePath.Contains(Fail, StringComparison.Ordinal))
            {
                throw new HttpRequestException(HttpRequestError.SecureConnectionError, "Fixture");
            }

            string data = uri.AbsolutePath switch
            {
                "/Statistics/Overview" => uri.Query == "?Last=True" ? Previous : Summary,
                "/Statistics/Avatar/AttendanceRate" => Ranks.Replace(":0.5", ":0.25"),
                "/Statistics/Avatar/UtilizationRate" => Ranks,
                "/Statistics/Avatar/HoldingRate" => Holding,
                "/Statistics/Team/Combination" => Teams,
                "/RoleCombat/Statistics" => """{"ScheduleId":32,"RecordTotal":0,"Timestamp":0,"BackupAvatarRates":[]}""",
                "/GachaLog/Statistics/CurrentEventStatistics" => """{"Status":0,"AvatarEvent":[],"AvatarEvent2":[],"WeaponEvent":[],"Chronicled":[],"PullsEnumerated":0}""",
                _ => throw new InvalidOperationException(uri.AbsolutePath),
            };
            if (uri.AbsolutePath.EndsWith("HoldingRate", StringComparison.Ordinal))
            {
                MidFlight?.Invoke();
            }

            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK) { Content = new StringContent("{\"retcode\":0,\"data\":" + data + "}") });
        }
    }
}
