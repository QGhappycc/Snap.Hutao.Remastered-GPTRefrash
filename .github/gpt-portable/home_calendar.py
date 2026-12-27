"""Apply and verify the public Home changes without replacing unrelated portable features."""
from pathlib import Path
import re
import shutil
import xml.etree.ElementTree as ET
from fps_settings import edit

PUBLIC = Path(__file__).resolve().parents[2] / 'src/Snap.Hutao.Remastered/Snap.Hutao.Remastered'
FILES = (
    'Service/Calendar/PublicCalendarClient.cs', 'Service/Calendar/PublicCalendarData.cs',
    'ViewModel/Home/AnnouncementViewModel.cs', 'ViewModel/Home/HomeActivity.cs',
    'UI/Xaml/View/Page/AnnouncementPage.xaml', 'UI/Xaml/View/Page/AnnouncementPage.xaml.cs',
    'ViewModel/Calendar/CalendarDay.cs', 'ViewModel/Calendar/CalendarViewModel.cs',
    'UI/Xaml/View/Card/CalendarCard.xaml', 'UI/Xaml/View/GuideView.xaml',
    'ViewModel/Guide/GuideViewModel.cs', 'ViewModel/Setting/SettingHomeViewModel.cs',
)
REMOVED = (
    'Service/Announcement/AnnouncementRegex.cs', 'Service/Announcement/AnnouncementService.cs',
    'Service/Announcement/IAnnouncementService.cs', 'Service/Hutao/HutaoAsAService.cs',
    'Service/Hutao/IHutaoAsAService.cs', 'ViewModel/Home/ActivityTemplateSelector.cs',
)
FORBIDDEN = ('HutaoAnnouncementControl', 'HutaoAnnouncementTemplate', 'GameAnnouncementPivot',
             'AnnouncementPivotItemContentTemplate', 'GetHutaoAnnouncementCollectionAsync',
             'GetAnnouncementWrapperAsync', 'GetActCalendarAsync', 'HutaoRetryKey',
             'InGameRetryKey', 'GreetingText', 'announcementTimer')


def verify(app):
    home = '\n'.join((app / name).read_text(encoding='utf-8') for name in FILES)
    for name in FORBIDDEN:
        assert name not in home, name
    for name in ('HomeDashboard', 'HomeActivityCalendar', 'HomeBirthdayCalendar', 'HomeBirthdayName',
                 'GetScheduleAsync', 'GetBirthdaysAsync', 'HomeAnnouncementActPreviewEnabled',
                 'IsHomeAnnouncementActivityCalendarPresented', 'UseCookies = false', 'AllowAutoRedirect = false'):
        assert name in home, name
    # A collapsed CommandBar on Home can fire Loaded without an OverflowPopup.
    # The native acrylic handler assumes one exists and aborts startup.
    page = (app / 'UI/Xaml/View/Page/AnnouncementPage.xaml').read_text(encoding='utf-8')
    assert '<CommandBar' not in page and '<AppBarButton' not in page
    assert 'x:Load="{x:Bind DataContext.HasRedeemCodes, Mode=OneWay}"' in page
    assert 'OnCopyCodeLoaded' in page and 'OnCopyCodeUnloaded' in page
    assert not any((app / path).exists() for path in REMOVED)
    for view in ('GuideView.xaml', 'Page/SettingPage.xaml', 'Page/AnnouncementPage.xaml', 'Card/CalendarCard.xaml'):
        path = app / 'UI/Xaml/View' / view
        ET.parse(path)
        assert 'ViewPageSettingHomeAnnouncementRegion' not in path.read_text(encoding='utf-8')
    assert 'SelectedCalendarServerTimeZoneOffset' in (app / 'UI/Xaml/View/GuideView.xaml').read_text(encoding='utf-8')


def apply(app):
    verify(PUBLIC)
    for path in FILES:
        (app / path).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(PUBLIC / path, app / path)
    for path in REMOVED:
        (app / path).unlink()

    # The snapshot has additional settings. Delete just the unused server selector.
    edit(app / 'UI/Xaml/View/Page/SettingPage.xaml', [
        (re.compile(r' +<cwc:SettingsCard\n +Description="\{shuxm:ResourceString Name=ViewPageSettingHomeAnnouncementRegionDescription\}".*?</cwc:SettingsCard>\n', re.S), ''),
    ])
    locales = list((PUBLIC / 'Resource/Localization').glob('SH.*resx'))
    assert len(locales) == 15
    for path in locales:
        target = app / 'Resource/Localization' / path.name
        text = path.read_text(encoding='utf-8')
        old = target.read_text(encoding='utf-8')
        changes = []
        for key in ('PreviewHeader', 'PreviewDescription', 'IsEnableDescription'):
            pattern = re.compile(r'<data name="ViewPageSettingHomeAnnouncementAct'+key+r'"[^>]*>.*?</data>', re.S)
            changes.append((pattern, pattern.search(text).group()))
        for key in re.findall(r'<data name="(ViewPageSettingHomeAnnouncementRegion(?:Header|Description)|ViewPageHomeGreetingText\w+)"', old):
            changes.append((re.compile(r'  <data name="'+key+r'"[^>]*>.*?</data>\n', re.S), ''))
        edit(target, changes)
        ET.parse(target)

    tests = app.with_name(app.name + '.Test')
    public_tests = PUBLIC.with_name(PUBLIC.name + '.Test')
    name = 'RuntimeBehavior/PublicCalendarTest.cs'
    shutil.copyfile(public_tests / name, tests / name)
    project = tests.name + '.csproj'
    lines = (public_tests / project).read_text(encoding='utf-8').splitlines()
    calendar = [line for line in lines if 'Link="Production/Calendar/' in line]
    assert len(calendar) == 2
    anchor = next(line for line in lines if 'Production/StartupPipeName.cs' in line)
    edit(tests / project, [(anchor, '\n'.join(calendar + [anchor]))])
    verify(app)
    print('::notice::Home has no announcement controls, loaders, timers or retry jobs. Public calendar, birthday and material cards retained.')


if __name__ == '__main__':
    verify(PUBLIC)
