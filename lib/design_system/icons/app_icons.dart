import 'package:flutter/cupertino.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// A consistent icon vocabulary: Cupertino first, Lucide for amenities and
/// states that have no clear Cupertino equivalent.
abstract final class AppIcons {
  static const IconData acUnit = CupertinoIcons.snow;
  static const IconData addCircleOutline = CupertinoIcons.add_circled;
  static const IconData arrowBackRounded = CupertinoIcons.chevron_back;
  static const IconData balcony = LucideIcons.fence;
  static const IconData bathtubOutlined = LucideIcons.bath;
  static const IconData bedOutlined = CupertinoIcons.bed_double;
  static const IconData calendarMonth = CupertinoIcons.calendar;
  static const IconData calendarMonthOutlined = CupertinoIcons.calendar;
  static const IconData cancelOutline = CupertinoIcons.xmark_circle;
  static const IconData cash = LucideIcons.banknote;
  static const IconData checkCircle = CupertinoIcons.checkmark_circle_fill;
  static const IconData checkCircleOutline = CupertinoIcons.checkmark_circle;
  static const IconData chevronLeft = CupertinoIcons.chevron_left;
  static const IconData chevronRight = CupertinoIcons.chevron_right;
  static const IconData circle = CupertinoIcons.circle_fill;
  static const IconData close = CupertinoIcons.xmark;
  static const IconData copy = CupertinoIcons.doc_on_doc;
  static const IconData creditcard = CupertinoIcons.creditcard;
  static const IconData dateRangeOutlined = CupertinoIcons.calendar;
  static const IconData elevator = LucideIcons.arrowUpDown;
  static const IconData errorOutline = CupertinoIcons.exclamationmark_circle;
  static const IconData eventBusy = CupertinoIcons.calendar_badge_minus;
  static const IconData favorite = CupertinoIcons.heart_fill;
  static const IconData favoriteBorder = CupertinoIcons.heart;
  static const IconData historyEdu = LucideIcons.scrollText;
  static const IconData home = CupertinoIcons.house_fill;
  static const IconData homeOutlined = CupertinoIcons.house;
  static const IconData imageNotSupportedOutlined = LucideIcons.imageOff;
  static const IconData imageOutlined = CupertinoIcons.photo;
  static const IconData infoOutline = CupertinoIcons.info_circle;
  static const IconData keyOutline = LucideIcons.keyRound;
  static const IconData kitchen = LucideIcons.cookingPot;
  static const IconData localLaundryService = LucideIcons.washingMachine;
  static const IconData location = CupertinoIcons.location;
  static const IconData localParking = CupertinoIcons.car;
  static const IconData lockOutlineRounded = CupertinoIcons.lock;
  static const IconData logout = CupertinoIcons.square_arrow_right;
  static const IconData mailOutlineRounded = CupertinoIcons.mail;
  static const IconData notificationsActiveOutlined = CupertinoIcons.bell_fill;
  static const IconData notificationsNone = CupertinoIcons.bell;
  static const IconData notificationsOffOutlined = CupertinoIcons.bell_slash;
  static const IconData notificationsOutlined = CupertinoIcons.bell;
  static const IconData peopleOutline = CupertinoIcons.person_2;
  static const IconData person = CupertinoIcons.person_fill;
  static const IconData personOutline = CupertinoIcons.person;
  static const IconData personOutlineRounded = CupertinoIcons.person;
  static const IconData phoneOutlined = CupertinoIcons.phone;
  static const IconData photoStack = CupertinoIcons.photo_on_rectangle;
  static const IconData pool = LucideIcons.waves;
  static const IconData radioButtonUnchecked = CupertinoIcons.circle;
  static const IconData radioChecked = CupertinoIcons.largecircle_fill_circle;
  static const IconData receipt = LucideIcons.receipt;
  static const IconData removeCircleOutline = CupertinoIcons.minus_circle;
  static const IconData schedule = CupertinoIcons.clock;
  static const IconData search = CupertinoIcons.search;
  static const IconData searchOff = LucideIcons.searchX;
  static const IconData shareOutlined = CupertinoIcons.share;
  static const IconData squareFootOutlined = LucideIcons.ruler;
  static const IconData starOutline = CupertinoIcons.star;
  static const IconData starRounded = CupertinoIcons.star_fill;
  static const IconData supportAgent = CupertinoIcons.headphones;
  static const IconData tag = CupertinoIcons.tag;
  static const IconData systemUpdateAlt = CupertinoIcons.arrow_down_to_line;
  static const IconData tuneOutlined = CupertinoIcons.slider_horizontal_3;
  static const IconData tv = CupertinoIcons.tv;
  static const IconData warningOutline =
      CupertinoIcons.exclamationmark_triangle;
  static const IconData waves = LucideIcons.waves;
  // Booking flow (dates · summary · details redesign, 2026-11).
  static const IconData tapHint = LucideIcons.pointer;
  static const IconData nights = LucideIcons.moon;
  static const IconData gavel = LucideIcons.gavel;
  static const IconData hourglass = LucideIcons.hourglass;
  static const IconData blocked = LucideIcons.ban;
  static const IconData apartment = LucideIcons.building2;
  static const IconData refresh = LucideIcons.refreshCw;
  static const IconData history = LucideIcons.history;
  static const IconData mapPin = LucideIcons.mapPin;
  static const IconData dateRange = LucideIcons.calendarRange;
  static const IconData check = LucideIcons.check;
  static const IconData ellipsis = LucideIcons.ellipsis;
  static const IconData checkCircleLine = LucideIcons.circleCheck;
  static const IconData xCircleLine = LucideIcons.circleX;
  static const IconData leave = LucideIcons.logOut;
  static const IconData wifi = CupertinoIcons.wifi;
  static const IconData wifiOff = LucideIcons.wifiOff;

  // Account, support and attachments (moved off the Material icon set).
  static const IconData add = CupertinoIcons.add;
  static const IconData bug = LucideIcons.bug;
  static const IconData camera = CupertinoIcons.camera;
  static const IconData chatBubble = CupertinoIcons.chat_bubble;
  static const IconData chatUnread = CupertinoIcons.chat_bubble_text;
  static const IconData darkMode = CupertinoIcons.moon;
  static const IconData deleteForever = CupertinoIcons.trash;
  static const IconData devicesOther = LucideIcons.monitorSmartphone;
  static const IconData document = CupertinoIcons.doc_text;
  static const IconData edit = CupertinoIcons.pencil;
  static const IconData expandMore = CupertinoIcons.chevron_down;
  static const IconData faq = CupertinoIcons.question_circle;
  static const IconData forum = CupertinoIcons.chat_bubble_2;
  static const IconData language = CupertinoIcons.globe;
  static const IconData link = CupertinoIcons.link;
  static const IconData luggage = LucideIcons.luggage;
  static const IconData password = LucideIcons.rectangleEllipsis;
  static const IconData phoneAndroid = LucideIcons.smartphone;
  static const IconData phoneIphone = CupertinoIcons.device_phone_portrait;
  static const IconData privacy = CupertinoIcons.lock_shield;
  static const IconData replay = CupertinoIcons.arrow_counterclockwise;
  static const IconData shield = CupertinoIcons.shield;
  static const IconData sync = CupertinoIcons.arrow_2_circlepath;
  static const IconData syncProblem = LucideIcons.refreshCwOff;
  static const IconData ticket = CupertinoIcons.ticket;
  static const IconData visibility = CupertinoIcons.eye;
  static const IconData visibilityOff = CupertinoIcons.eye_slash;

  // Directional: these mirror with the text direction (`matchTextDirection`),
  // as the Material versions did. The Cupertino glyphs do not set the flag, so
  // the same code points are declared here with it on.
  static const IconData chevronForward = CupertinoIcons.right_chevron;
  static const IconData helpOutline = IconData(
    0xf78f, // CupertinoIcons.question_circle
    fontFamily: CupertinoIcons.iconFont,
    fontPackage: CupertinoIcons.iconFontPackage,
    matchTextDirection: true,
  );
  static const IconData reply = IconData(
    0xf4c6, // CupertinoIcons.reply
    fontFamily: CupertinoIcons.iconFont,
    fontPackage: CupertinoIcons.iconFontPackage,
    matchTextDirection: true,
  );
  static const IconData send = IconData(
    0xf733, // CupertinoIcons.paperplane
    fontFamily: CupertinoIcons.iconFont,
    fontPackage: CupertinoIcons.iconFontPackage,
    matchTextDirection: true,
  );
}
