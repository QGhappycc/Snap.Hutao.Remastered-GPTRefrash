using System.Net;
using Snap.Hutao.Remastered.Service.Calendar;

const string valid = """
    {"draft":false,"prerelease":false,"tag_name":"v2.0.200.261231",
    "html_url":"https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v2.0.200.261231",
    "assets":[{"name":"Snap.Hutao.Remastered-2.0.200.261231-Portable-Full-win-x64.zip","state":"uploaded","size":500},
              {"name":"SHA256SUMS.txt","state":"uploaded","size":50}]}
    """;
var original = valid.Replace("2.0.200", "0.2.99");
var next = valid.Replace("200.261231","201.270101");
static async Task Check(Version? expected, string feed)
{
    using var client = new HttpClient(new Fixture(feed));
    if (await ReleaseFeed.ResolveAsync(client, CancellationToken.None) != expected)
        throw new Exception("Unexpected update selection");
}

foreach (string invalid in new[] { original, valid.Replace("200.", "300."), valid.Replace("261231", "261232"),
    valid.Replace("false","true"), valid.Replace("uploaded","failed"), valid.Replace("SHA256SUMS","other"),
    valid.Replace("github.com","example.org"), valid.Replace("Full","Update"), "{}", "null" })
    await Check(null, $"[{invalid}]");
await Check(null, valid);
await Check(new Version(2,0,201,270101), $"[{original},{next},{valid}]");
await Check(new Version(2,0,200,261231), $"[{valid},{original}]");
Console.WriteLine("MD3 feed isolation passed");

if (args.Contains("--live"))
{
    using var client = new HttpClient(new HttpClientHandler { AllowAutoRedirect = false });
    client.DefaultRequestHeaders.UserAgent.ParseAdd("Hutao-GPT-MD3/2.0");
    using var timeout = new CancellationTokenSource(TimeSpan.FromSeconds(20));
    Version? current = await ReleaseFeed.ResolveAsync(client, timeout.Token);
    Console.WriteLine($"Live MD3 offer: {current}");
    if (current != new Version(2, 0, 200, 261231)) throw new Exception("Unexpected live MD3 version");
}

sealed class Fixture(string feed) : HttpMessageHandler
{
    protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken token)
    {
        if (request.RequestUri?.AbsoluteUri != Md3Feed.Url) throw new Exception("Wrong feed");
        return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK) { Content = new StringContent(feed) });
    }
}
