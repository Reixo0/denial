/// Public Larks localization APIs.
library;

export 'l10n/generated/app_localizations.dart'
    show AppLocalizations, lookupAppLocalizations;
export 'l10n/generated/app_localizations_en.dart' show AppLocalizationsEn;
export 'l10n/generated/app_localizations_zh.dart' show AppLocalizationsZh;
export 'src/localization/larks_localizations.dart'
    show
        LarksLocalizationScope,
        LarksLocalizationsBuildContext,
        localizedBatteryLine,
        localizedBatteryState,
        localizedChargeProtocol,
        localizedClockDigits,
        localizedClockIs24Hour,
        localizedLongDate,
        localizedMonth,
        localizedShortDate,
        localizedThermalSensor,
        localizedTime,
        localizedWeekday,
        localizedWindowTitle;
