// Copyright (c) DGP Studio. All rights reserved.
// Licensed under the MIT license.

using Microsoft.UI.Xaml;
using Microsoft.Web.WebView2.Core;
using Windows.Graphics;
using Windows.System;

namespace Snap.Hutao.Remastered.UI.Xaml.View.Window.WebView2;

public sealed class UpdateLogContentProvider : IWebView2ContentProvider
{
    private const string ReleaseNotesUrl = "https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v2.0.200.261231";

    public ElementTheme ActualTheme { get; set; }

    public CoreWebView2? CoreWebView2 { get; set; }

    public Action? CloseWindowAction { get; set; }

    public ValueTask InitializeAsync(IServiceProvider serviceProvider, CancellationToken token)
    {
        ArgumentNullException.ThrowIfNull(CoreWebView2);
        CoreWebView2.NewWindowRequested += OnNewWindowRequested;
        CoreWebView2.NavigationCompleted += OnInitialNavigationCompleted;
        CoreWebView2.Navigate(ReleaseNotesUrl);
        return ValueTask.CompletedTask;
    }

    public RectInt32 InitializePosition(RectInt32 parentRect, double parentDpi)
    {
        return WebView2WindowPosition.Vertical(parentRect, parentDpi);
    }

    public void Unload()
    {
        if (CoreWebView2 is not null)
        {
            CoreWebView2.NewWindowRequested -= OnNewWindowRequested;
            CoreWebView2.NavigationCompleted -= OnInitialNavigationCompleted;
        }
    }

    private static void OnInitialNavigationCompleted(CoreWebView2 sender, CoreWebView2NavigationCompletedEventArgs args)
    {
        if (args.WebErrorStatus is CoreWebView2WebErrorStatus.OperationCanceled)
        {
            return;
        }

        // Handle only the initial request. Never replace a page the user follows from the release notes.
        sender.NavigationCompleted -= OnInitialNavigationCompleted;
        if (args.IsSuccess && args.HttpStatusCode < 400)
        {
            return;
        }

        sender.NavigateToString($$"""
            <!doctype html>
            <html lang="en"><head>
            <meta charset="utf-8">
            <meta name="viewport" content="width=device-width, initial-scale=1">
            <title>Hutao GPT MD3 · Release notes | 更新日志</title>
            <style>
              :root { color-scheme: light dark; font: 16px/1.6 system-ui, sans-serif;
                      --base: #fff8f7; --surface: #f6ecec; --ink: #24191c; --primary: #863c49 }
              @media (prefers-color-scheme: dark) {
                :root { --base: #191316; --surface: #332b30; --ink: #f5e0e4; --primary: #ffb2bb }
              }
              html { background: var(--base); padding: 1.25rem }
              body { margin: 4vh auto; max-width: 34rem; padding: 1.5rem 2rem; border-radius: 28px;
                     background: var(--surface); color: var(--ink); overflow-wrap: anywhere }
              h1, h2 { font-size: 1.375rem; margin: 0 } h2 { margin-top: 2rem }
              a { color: var(--primary); font-weight: 600; text-underline-offset: 4px }
              a:focus-visible { outline: 2px solid; outline-offset: 3px }
            </style>
            </head><body>
            <h1>Hutao GPT MD3 release notes</h1>
            <p>GitHub could not load. Check your connection, then
            <a href="{{ReleaseNotesUrl}}">try again</a> or
            <a href="{{ReleaseNotesUrl}}" target="_blank" rel="noopener">open in your browser</a>.</p>
            <section lang="zh-CN"><h2>Hutao GPT MD3重构版更新日志</h2>
            <p>暂时无法加载 GitHub 发布页。请检查网络后<a href="{{ReleaseNotesUrl}}">重试</a>，或
            <a href="{{ReleaseNotesUrl}}" target="_blank" rel="noopener">在浏览器中打开</a>。</p></section>
            </body></html>
            """);
    }

    private static void OnNewWindowRequested(object? sender, CoreWebView2NewWindowRequestedEventArgs e)
    {
        e.Handled = true;
        if (e.IsUserInitiated && Uri.TryCreate(e.Uri, UriKind.Absolute, out Uri? uri) && uri.Scheme == Uri.UriSchemeHttps)
        {
            _ = Launcher.LaunchUriAsync(uri);
        }
    }
}
