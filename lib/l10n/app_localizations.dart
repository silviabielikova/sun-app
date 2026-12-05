import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_cs.dart';
import 'app_localizations_en.dart';
import 'app_localizations_sk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('cs'),
    Locale('en'),
    Locale('sk'),
  ];

  /// The title shown in the app bar
  ///
  /// In en, this message translates to:
  /// **'My App'**
  String get appTitle;

  /// No description provided for @poiTypeRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get poiTypeRestaurant;

  /// No description provided for @poiTypeFastFood.
  ///
  /// In en, this message translates to:
  /// **'Fast Food'**
  String get poiTypeFastFood;

  /// No description provided for @poiTypeCafe.
  ///
  /// In en, this message translates to:
  /// **'Café'**
  String get poiTypeCafe;

  /// No description provided for @poiTypeBar.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get poiTypeBar;

  /// No description provided for @poiTypePub.
  ///
  /// In en, this message translates to:
  /// **'Pub'**
  String get poiTypePub;

  /// No description provided for @poiTypeSportsPitch.
  ///
  /// In en, this message translates to:
  /// **'Sports Pitch'**
  String get poiTypeSportsPitch;

  /// No description provided for @poiTypeFitnessStation.
  ///
  /// In en, this message translates to:
  /// **'Fitness Station'**
  String get poiTypeFitnessStation;

  /// No description provided for @poiTypeOutdoorSeating.
  ///
  /// In en, this message translates to:
  /// **'Outdoor Seating'**
  String get poiTypeOutdoorSeating;

  /// No description provided for @poiTypeBench.
  ///
  /// In en, this message translates to:
  /// **'Bench'**
  String get poiTypeBench;

  /// No description provided for @poiTypePicnicTable.
  ///
  /// In en, this message translates to:
  /// **'Picnic Table'**
  String get poiTypePicnicTable;

  /// No description provided for @poiTypePark.
  ///
  /// In en, this message translates to:
  /// **'Park'**
  String get poiTypePark;

  /// No description provided for @poiTypeGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get poiTypeGarden;

  /// No description provided for @poiTypePlayground.
  ///
  /// In en, this message translates to:
  /// **'Playground'**
  String get poiTypePlayground;

  /// No description provided for @poiTypeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get poiTypeUnknown;

  /// No description provided for @poiTypeCategoryFoodVenue.
  ///
  /// In en, this message translates to:
  /// **'Food Venue'**
  String get poiTypeCategoryFoodVenue;

  /// No description provided for @poiTypeCategorySport.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get poiTypeCategorySport;

  /// No description provided for @poiTypeCategoryOutside.
  ///
  /// In en, this message translates to:
  /// **'Outside'**
  String get poiTypeCategoryOutside;

  /// No description provided for @filterResetAll.
  ///
  /// In en, this message translates to:
  /// **'Reset all filters'**
  String get filterResetAll;

  /// No description provided for @filterFavouritesOnly.
  ///
  /// In en, this message translates to:
  /// **'My favourites only'**
  String get filterFavouritesOnly;

  /// No description provided for @filterOutdoorSeating.
  ///
  /// In en, this message translates to:
  /// **'With outdoor seating'**
  String get filterOutdoorSeating;

  /// No description provided for @sunExposureSunny.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get sunExposureSunny;

  /// No description provided for @sunExposurePartlyShaded.
  ///
  /// In en, this message translates to:
  /// **'PartlyShaded'**
  String get sunExposurePartlyShaded;

  /// No description provided for @sunExposureShaded.
  ///
  /// In en, this message translates to:
  /// **'Shade'**
  String get sunExposureShaded;

  /// No description provided for @sunExposureUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get sunExposureUnknown;

  /// No description provided for @favouritesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Search for your favourite places and save them. They will appear here.'**
  String get favouritesEmpty;

  /// No description provided for @favouritesEmptyCategory.
  ///
  /// In en, this message translates to:
  /// **'You have no favourites in the selected categories yet. Search for your favourite places and save them.'**
  String get favouritesEmptyCategory;

  /// No description provided for @weatherClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get weatherClear;

  /// No description provided for @weatherPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get weatherPartlyCloudy;

  /// No description provided for @weatherCloudy.
  ///
  /// In en, this message translates to:
  /// **'Cloudy'**
  String get weatherCloudy;

  /// No description provided for @weatherFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get weatherFog;

  /// No description provided for @weatherRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get weatherRain;

  /// No description provided for @weatherSleet.
  ///
  /// In en, this message translates to:
  /// **'Sleet'**
  String get weatherSleet;

  /// No description provided for @weatherSnow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get weatherSnow;

  /// No description provided for @weatherThunder.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get weatherThunder;

  /// No description provided for @noWeatherAvailable.
  ///
  /// In en, this message translates to:
  /// **'Weather unavailable'**
  String get noWeatherAvailable;

  /// No description provided for @night.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get night;

  /// No description provided for @attributeOutdoorSeating.
  ///
  /// In en, this message translates to:
  /// **'Outdoor seating'**
  String get attributeOutdoorSeating;

  /// No description provided for @attributeAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get attributeAccess;

  /// No description provided for @attributeSurface.
  ///
  /// In en, this message translates to:
  /// **'Surface'**
  String get attributeSurface;

  /// No description provided for @valueYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get valueYes;

  /// No description provided for @valueNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get valueNo;

  /// No description provided for @openingHoursClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get openingHoursClosed;

  /// No description provided for @weekdayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekdaySaturday;

  /// No description provided for @weekdaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekdaySunday;

  /// No description provided for @searchResultsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get searchResultsEmpty;

  /// No description provided for @favouritePlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favourite places'**
  String get favouritePlacesTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['cs', 'en', 'sk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'cs':
      return AppLocalizationsCs();
    case 'en':
      return AppLocalizationsEn();
    case 'sk':
      return AppLocalizationsSk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
