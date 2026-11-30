import 'package:flutter/widgets.dart';

/// Phosphor icon glyphs from the bundled Regular and Fill icon fonts.
abstract final class AppIcons {
  static const String _regular = 'PhosphorRegular';
  static const String _fill = 'PhosphorFill';

  static const IconData play = IconData(0xe3d0, fontFamily: _regular);
  static const IconData playFill = IconData(0xe3d0, fontFamily: _fill);
  static const IconData pause = IconData(0xe39e, fontFamily: _regular);
  static const IconData pauseFill = IconData(0xe39e, fontFamily: _fill);
  static const IconData skipForward = IconData(0xe5a6, fontFamily: _regular);
  static const IconData skipForwardFill = IconData(0xe5a6, fontFamily: _fill);
  static const IconData skipBack = IconData(0xe5a4, fontFamily: _regular);
  static const IconData skipBackFill = IconData(0xe5a4, fontFamily: _fill);
  static const IconData shuffle = IconData(0xe422, fontFamily: _regular);
  static const IconData shuffleFill = IconData(0xe422, fontFamily: _fill);
  static const IconData repeat = IconData(0xe3f6, fontFamily: _regular);
  static const IconData repeatFill = IconData(0xe3f6, fontFamily: _fill);
  static const IconData repeatOnce = IconData(0xe3f8, fontFamily: _regular);
  static const IconData repeatOnceFill = IconData(0xe3f8, fontFamily: _fill);
  static const IconData heart = IconData(0xe2a8, fontFamily: _regular);
  static const IconData heartFill = IconData(0xe2a8, fontFamily: _fill);
  static const IconData playlist = IconData(0xe6aa, fontFamily: _regular);
  static const IconData playlistFill = IconData(0xe6aa, fontFamily: _fill);
  static const IconData queue = IconData(0xe6ac, fontFamily: _regular);
  static const IconData queueFill = IconData(0xe6ac, fontFamily: _fill);
  static const IconData musicNotes = IconData(0xe340, fontFamily: _regular);
  static const IconData musicNotesFill = IconData(0xe340, fontFamily: _fill);
  static const IconData musicNoteSimple = IconData(
    0xe33e,
    fontFamily: _regular,
  );
  static const IconData musicNoteSimpleFill = IconData(
    0xe33e,
    fontFamily: _fill,
  );
  static const IconData vinylRecord = IconData(0xecac, fontFamily: _regular);
  static const IconData vinylRecordFill = IconData(0xecac, fontFamily: _fill);
  static const IconData waveform = IconData(0xe802, fontFamily: _regular);
  static const IconData waveformFill = IconData(0xe802, fontFamily: _fill);
  static const IconData equalizer = IconData(0xebbc, fontFamily: _regular);
  static const IconData equalizerFill = IconData(0xebbc, fontFamily: _fill);
  static const IconData speakerHigh = IconData(0xe44a, fontFamily: _regular);
  static const IconData speakerHighFill = IconData(0xe44a, fontFamily: _fill);
  static const IconData house = IconData(0xe2c2, fontFamily: _regular);
  static const IconData houseFill = IconData(0xe2c2, fontFamily: _fill);
  static const IconData magnifyingGlass = IconData(
    0xe30c,
    fontFamily: _regular,
  );
  static const IconData magnifyingGlassFill = IconData(
    0xe30c,
    fontFamily: _fill,
  );
  static const IconData books = IconData(0xe758, fontFamily: _regular);
  static const IconData booksFill = IconData(0xe758, fontFamily: _fill);
  static const IconData user = IconData(0xe4c2, fontFamily: _regular);
  static const IconData userFill = IconData(0xe4c2, fontFamily: _fill);
  static const IconData userCircle = IconData(0xe4c4, fontFamily: _regular);
  static const IconData userCircleFill = IconData(0xe4c4, fontFamily: _fill);
  static const IconData gear = IconData(0xe270, fontFamily: _regular);
  static const IconData gearFill = IconData(0xe270, fontFamily: _fill);
  static const IconData fingerprint = IconData(0xe23e, fontFamily: _regular);
  static const IconData fingerprintFill = IconData(0xe23e, fontFamily: _fill);
  static const IconData scanSmiley = IconData(0xebb4, fontFamily: _regular);
  static const IconData scanSmileyFill = IconData(0xebb4, fontFamily: _fill);
  static const IconData shieldCheck = IconData(0xe40c, fontFamily: _regular);
  static const IconData shieldCheckFill = IconData(0xe40c, fontFamily: _fill);
  static const IconData shieldWarning = IconData(0xe412, fontFamily: _regular);
  static const IconData shieldWarningFill = IconData(0xe412, fontFamily: _fill);
  static const IconData deviceMobile = IconData(0xe1e0, fontFamily: _regular);
  static const IconData deviceMobileFill = IconData(0xe1e0, fontFamily: _fill);
  static const IconData plus = IconData(0xe3d4, fontFamily: _regular);
  static const IconData plusFill = IconData(0xe3d4, fontFamily: _fill);
  static const IconData trash = IconData(0xe4a6, fontFamily: _regular);
  static const IconData trashFill = IconData(0xe4a6, fontFamily: _fill);
  static const IconData pencilSimple = IconData(0xe3b4, fontFamily: _regular);
  static const IconData pencilSimpleFill = IconData(0xe3b4, fontFamily: _fill);
  static const IconData x = IconData(0xe4f6, fontFamily: _regular);
  static const IconData xFill = IconData(0xe4f6, fontFamily: _fill);
  static const IconData check = IconData(0xe182, fontFamily: _regular);
  static const IconData checkFill = IconData(0xe182, fontFamily: _fill);
  static const IconData caretDown = IconData(0xe136, fontFamily: _regular);
  static const IconData caretDownFill = IconData(0xe136, fontFamily: _fill);
  static const IconData caretLeft = IconData(0xe138, fontFamily: _regular);
  static const IconData caretLeftFill = IconData(0xe138, fontFamily: _fill);
  static const IconData caretRight = IconData(0xe13a, fontFamily: _regular);
  static const IconData caretRightFill = IconData(0xe13a, fontFamily: _fill);
  static const IconData arrowLeft = IconData(0xe058, fontFamily: _regular);
  static const IconData arrowLeftFill = IconData(0xe058, fontFamily: _fill);
  static const IconData arrowRight = IconData(0xe06c, fontFamily: _regular);
  static const IconData arrowRightFill = IconData(0xe06c, fontFamily: _fill);
  static const IconData dotsThreeVertical = IconData(
    0xe208,
    fontFamily: _regular,
  );
  static const IconData dotsThreeVerticalFill = IconData(
    0xe208,
    fontFamily: _fill,
  );
  static const IconData warningCircle = IconData(0xe4e2, fontFamily: _regular);
  static const IconData warningCircleFill = IconData(0xe4e2, fontFamily: _fill);
  static const IconData wifiSlash = IconData(0xe4f2, fontFamily: _regular);
  static const IconData wifiSlashFill = IconData(0xe4f2, fontFamily: _fill);
  static const IconData arrowClockwise = IconData(0xe036, fontFamily: _regular);
  static const IconData arrowClockwiseFill = IconData(
    0xe036,
    fontFamily: _fill,
  );
  static const IconData signOut = IconData(0xe42a, fontFamily: _regular);
  static const IconData signOutFill = IconData(0xe42a, fontFamily: _fill);
  static const IconData signIn = IconData(0xe428, fontFamily: _regular);
  static const IconData signInFill = IconData(0xe428, fontFamily: _fill);
  static const IconData eye = IconData(0xe220, fontFamily: _regular);
  static const IconData eyeFill = IconData(0xe220, fontFamily: _fill);
  static const IconData eyeSlash = IconData(0xe224, fontFamily: _regular);
  static const IconData eyeSlashFill = IconData(0xe224, fontFamily: _fill);
  static const IconData envelopeSimple = IconData(0xe218, fontFamily: _regular);
  static const IconData envelopeSimpleFill = IconData(
    0xe218,
    fontFamily: _fill,
  );
  static const IconData lockSimple = IconData(0xe308, fontFamily: _regular);
  static const IconData lockSimpleFill = IconData(0xe308, fontFamily: _fill);
  static const IconData lockKey = IconData(0xe2fe, fontFamily: _regular);
  static const IconData lockKeyFill = IconData(0xe2fe, fontFamily: _fill);
  static const IconData key = IconData(0xe2d6, fontFamily: _regular);
  static const IconData keyFill = IconData(0xe2d6, fontFamily: _fill);
  static const IconData clock = IconData(0xe19a, fontFamily: _regular);
  static const IconData clockFill = IconData(0xe19a, fontFamily: _fill);
  static const IconData timer = IconData(0xe492, fontFamily: _regular);
  static const IconData timerFill = IconData(0xe492, fontFamily: _fill);
  static const IconData list = IconData(0xe2f0, fontFamily: _regular);
  static const IconData listFill = IconData(0xe2f0, fontFamily: _fill);
  static const IconData folderSimplePlus = IconData(
    0xe25e,
    fontFamily: _regular,
  );
  static const IconData folderSimplePlusFill = IconData(
    0xe25e,
    fontFamily: _fill,
  );
  static const IconData musicNotesPlus = IconData(0xeb7c, fontFamily: _regular);
  static const IconData musicNotesPlusFill = IconData(
    0xeb7c,
    fontFamily: _fill,
  );
  static const IconData minusCircle = IconData(0xe32c, fontFamily: _regular);
  static const IconData minusCircleFill = IconData(0xe32c, fontFamily: _fill);
}
