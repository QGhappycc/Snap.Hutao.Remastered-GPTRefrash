// Copyright (c) DGP Studio. All rights reserved.
// Licensed under the MIT license.

using CommunityToolkit.Mvvm.ComponentModel;
using Snap.Hutao.Remastered.Core.ExceptionService;
using Snap.Hutao.Remastered.Service.Calendar;
using Snap.Hutao.Remastered.Service.GachaLog.Factory;
using Snap.Hutao.Remastered.Service.Metadata;
using Snap.Hutao.Remastered.Service.Metadata.ContextAbstraction;
using Snap.Hutao.Remastered.Web.Hutao.GachaLog;

namespace Snap.Hutao.Remastered.ViewModel.GachaLog;

[BindableCustomPropertyProvider]
[Service(ServiceLifetime.Scoped)]
public sealed partial class HutaoCloudStatisticsViewModel : Abstraction.ViewModelSlim
{
    private readonly IMetadataService metadataService;
    private readonly ITaskContext taskContext;

    [GeneratedConstructor(CallBaseConstructor = true)]
    public partial HutaoCloudStatisticsViewModel(IServiceProvider serviceProvider);

    [ObservableProperty]
    public partial HutaoStatistics? Statistics { get; set; }

    [ObservableProperty]
    public partial string Summary { get; set; } = string.Empty;

    [ObservableProperty]
    public partial bool Busy { get; set; }

    protected override Task LoadAsync() => IsInitialized ? Task.CompletedTask : RefreshStatisticsAsync();

    [Command("RefreshStatisticsCommand")]
    private async Task RefreshStatisticsAsync()
    {
        if (Busy)
        {
            return;
        }

        Busy = true;
        try
        {
            await taskContext.SwitchToBackgroundAsync();
            GachaEventStatistics? sample = await PublicFeedClient.Shared.GetWishStatisticsAsync(XamlApplicationLifetime.ShutdownToken).ConfigureAwait(false);
            HutaoStatistics? statistics = null;
            string summary = SH.ViewStatsUnavailable;
            if (sample is not null)
            {
                long total = sample.AvatarEvent.Concat(sample.AvatarEvent2).Concat(sample.WeaponEvent).Concat(sample.Chronicled)
                    .Sum(item => (long)item.Count);
                if (total == 0)
                {
                    summary = SH.ViewStatsEmpty;
                }
                else if (await metadataService.InitializeAsync().ConfigureAwait(false))
                {
                    HutaoStatisticsFactoryMetadataContext context = await metadataService
                        .GetContextAsync<HutaoStatisticsFactoryMetadataContext>(XamlApplicationLifetime.ShutdownToken).ConfigureAwait(false);
                    try
                    {
                        statistics = new HutaoStatisticsFactory(context).Create(sample);
                        summary = SH.FormatViewStatsPulls(total);
                    }
                    catch (Exception ex) when (ex is InvalidOperationException or KeyNotFoundException or ArgumentException or HutaoException)
                    {
                        // The active banners must also be known to the local metadata.
                        summary = SH.ViewStatsPartial;
                    }
                }
            }

            await taskContext.SwitchToMainThreadAsync();
            Statistics = statistics;
            Summary = $"Hutao Extended · {summary}";
            IsInitialized = true;
        }
        catch (ObjectDisposedException)
        {
            // Parent view closed.
        }
        finally
        {
            await taskContext.SwitchToMainThreadAsync();
            Busy = false;
        }
    }
}
