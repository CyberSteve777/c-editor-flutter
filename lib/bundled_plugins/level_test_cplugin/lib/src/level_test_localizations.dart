import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' as intl;

import 'package:c_editor/plugin_api/c_plugin_host.dart';
import 'package:c_editor/plugins/plugin_arb.dart';

typedef _LevelTestTranslator =
    String Function(String key, Map<String, Object?> args);

/// Typed access to the level testing plugin's ARB messages.
class LevelTestLocalizations {
  factory LevelTestLocalizations(CPluginHost host, BuildContext context) {
    return LevelTestLocalizations._(
      intl.Intl.canonicalizedLocale(Localizations.localeOf(context).toString()),
      (key, args) => host.localize(context, key, null, args),
    );
  }

  const LevelTestLocalizations._(this.localeName, this._translate);

  /// Resolves plugin assets without a host, including English ARB fallback.
  factory LevelTestLocalizations.fromArbAssets(
    String localeName,
    Map<String, String> assets,
  ) {
    final canonical = intl.Intl.canonicalizedLocale(localeName);
    final languageCode = canonical.split('_').first.toLowerCase();
    return LevelTestLocalizations._(canonical, (key, args) {
      final entry = lookupPluginArbEntry(
        (path) => assets[path],
        languageCode,
        key,
      );
      if (entry == null) return key;
      return formatPluginArbMessage(
        entry.pattern,
        args: args,
        locale: canonical,
        placeholders: entry.placeholders,
      );
    });
  }

  /// Loads only bundled ARBs for routes opened before the plugin is available.
  static Future<LevelTestLocalizations> loadBundled(
    BuildContext context,
  ) async {
    final bundle = DefaultAssetBundle.of(context);
    final localeName = Localizations.localeOf(context).toString();
    final assets = <String, String>{};
    for (final language in const ['en', 'zh', 'ru']) {
      final relativePath = 'l10n/$language.arb';
      assets[relativePath] = await bundle.loadString(
        'lib/bundled_plugins/level_test_cplugin/assets/$relativePath',
      );
    }
    return LevelTestLocalizations.fromArbAssets(localeName, assets);
  }

  final String localeName;
  final _LevelTestTranslator _translate;

  String _message(String key, [Map<String, Object?> args = const {}]) =>
      _translate(key, args);

  String get levelTestPackageUnavailable =>
      _message('levelTestPackageUnavailable');

  String get exportSelectLevels => _message('exportSelectLevels');

  String get exportSelectFile => _message('exportSelectFile');

  String get exportNoFilesFound => _message('exportNoFilesFound');

  String get cancelExportTitle => _message('cancelExportTitle');

  String get cancelExportMessage => _message('cancelExportMessage');

  String get exportDisclaimerTitle => _message('exportDisclaimerTitle');

  String get exportDisclaimerBody => _message('exportDisclaimerBody');

  String get exportPatchedGameDownload => _message('exportPatchedGameDownload');

  String get exportPatchedGameBody => _message('exportPatchedGameBody');

  String get exportPatchedGameHuggingFace =>
      _message('exportPatchedGameHuggingFace');

  String get exportPatchedGameBaidu => _message('exportPatchedGameBaidu');

  String get exportDisclaimerDoNotShowAgain =>
      _message('exportDisclaimerDoNotShowAgain');

  String get exportPackageProgressTitle =>
      _message('exportPackageProgressTitle');

  String get exportPackageProgressNotice =>
      _message('exportPackageProgressNotice');

  String get exportProceed => _message('exportProceed');

  String get exportBegin => _message('exportBegin');

  String get exportStatusCreatingRton => _message('exportStatusCreatingRton');

  String get exportStatusUnpackingRsb => _message('exportStatusUnpackingRsb');

  String get exportStatusUnpackingRsg => _message('exportStatusUnpackingRsg');

  String get exportStatusInjecting => _message('exportStatusInjecting');

  String get exportStatusRepackingRsg => _message('exportStatusRepackingRsg');

  String get exportStatusRepackingRsb => _message('exportStatusRepackingRsb');

  String get exportStatusFinalizing => _message('exportStatusFinalizing');

  String get exportAssignmentProposalTitle =>
      _message('exportAssignmentProposalTitle');

  String get exportDifficultyReplacementNotice =>
      _message('exportDifficultyReplacementNotice');

  String get exportWorld => _message('exportWorld');

  String get exportLevelNumber => _message('exportLevelNumber');

  String exportLevelShort(int level) =>
      _message('exportLevelShort', {'level': level});

  String get exportFinish => _message('exportFinish');

  String get exportSuccessTitle => _message('exportSuccessTitle');

  String exportSuccessMessage(String file, {bool bindingPatchApplied = true}) =>
      _message('exportSuccessMessage', {
        'file': file,
        'bindingNotice': bindingPatchApplied
            ? exportApkBindingAppliedNotice
            : exportApkBindingNotAppliedNotice,
      });

  String get exportApkBindingAppliedNotice =>
      _message('exportApkBindingAppliedNotice');

  String get exportApkBindingNotAppliedNotice =>
      _message('exportApkBindingNotAppliedNotice');

  String get exportApkBindingNotAppliedWarning =>
      _message('exportApkBindingNotAppliedWarning');

  String get exportCancelled => _message('exportCancelled');

  String exportDuplicateAssignment(String world, int level) =>
      _message('exportDuplicateAssignment', {'world': world, 'level': level});

  String get exportAssignmentIncomplete =>
      _message('exportAssignmentIncomplete');

  String get exportConfirmationTitle => _message('exportConfirmationTitle');

  String get exportConfirmationBody => _message('exportConfirmationBody');

  String get exportFinalCheckTitle => _message('exportFinalCheckTitle');

  String get exportFinalCheckBody => _message('exportFinalCheckBody');

  String exportTargetArchive(String file) =>
      _message('exportTargetArchive', {'file': file});

  String get exportStart => _message('exportStart');

  String get exportAssignmentProposalBody =>
      _message('exportAssignmentProposalBody');

  String get rootFolder => _message('rootFolder');

  String get reselectFiles => _message('reselectFiles');

  String get validationReviewRequest => _message('validationReviewRequest');

  String get validationRecommendation => _message('validationRecommendation');

  String get exportApkPickerBody => _message('exportApkPickerBody');

  String get exportApkChooseFile => _message('exportApkChooseFile');

  String get exportApkChooseInstalledGame =>
      _message('exportApkChooseInstalledGame');

  String get exportApkInstalledGamesTitle =>
      _message('exportApkInstalledGamesTitle');

  String get exportApkInstalledGamesNotice =>
      _message('exportApkInstalledGamesNotice');

  String get exportApkInstalledGamesLoading =>
      _message('exportApkInstalledGamesLoading');

  String get exportApkInstalledGamesEmpty =>
      _message('exportApkInstalledGamesEmpty');

  String get exportApkInstalledGamesUnavailable =>
      _message('exportApkInstalledGamesUnavailable');

  String get exportApkInstalledGameUnavailable =>
      _message('exportApkInstalledGameUnavailable');

  String get exportApkInstalledGameUnreadable =>
      _message('exportApkInstalledGameUnreadable');

  String get exportApkInstalledGameSplit =>
      _message('exportApkInstalledGameSplit');

  String exportApkInstalledGameVersion(String version) =>
      _message('exportApkInstalledGameVersion', {'version': version});

  String get exportApkSaveResult => _message('exportApkSaveResult');

  String get exportApkInstallResult => _message('exportApkInstallResult');

  String get exportApkWebDownloadNotice =>
      _message('exportApkWebDownloadNotice');

  String get exportExitScreen => _message('exportExitScreen');

  String get exportApkBackupSigning => _message('exportApkBackupSigning');

  String get exportApkRestoreSigning => _message('exportApkRestoreSigning');

  String get exportApkSigningBackupNotice =>
      _message('exportApkSigningBackupNotice');

  String get exportApkInvalidSelection => _message('exportApkInvalidSelection');

  String get exportApkLibraryRequired => _message('exportApkLibraryRequired');

  String get exportApkOperationFailed => _message('exportApkOperationFailed');

  String get exportApkSaveFailed => _message('exportApkSaveFailed');

  String get exportApkSigningOperationFailed =>
      _message('exportApkSigningOperationFailed');

  String get exportApkErrorUnsupported => _message('exportApkErrorUnsupported');

  String get exportApkErrorInvalid => _message('exportApkErrorInvalid');

  String exportApkErrorMissingSlot(String slot) =>
      _message('exportApkErrorMissingSlot', {'slot': slot});

  String get exportApkErrorStorage => _message('exportApkErrorStorage');

  String get exportApkErrorBrowser => _message('exportApkErrorBrowser');

  String get exportApkErrorSigning => _message('exportApkErrorSigning');

  String get exportApkErrorSigningBackup =>
      _message('exportApkErrorSigningBackup');

  String get exportApkStatusInspecting => _message('exportApkStatusInspecting');

  String get exportApkStatusPreparingSigning =>
      _message('exportApkStatusPreparingSigning');

  String get exportApkStatusWriting => _message('exportApkStatusWriting');

  String get exportApkStatusSigning => _message('exportApkStatusSigning');

  String get exportApkStatusVerifying => _message('exportApkStatusVerifying');

  String get exportApkStorageTitle => _message('exportApkStorageTitle');

  String get exportApkErrorWorkerVersion =>
      _message('exportApkErrorWorkerVersion');

  String exportApkStorageDetails(
    String location,
    String required,
    String available,
  ) => _message('exportApkStorageDetails', {
    'location': location,
    'required': required,
    'available': available,
  });

  String get exportApkStorageUnknown => _message('exportApkStorageUnknown');

  String get exportApkStorageAccessTitle =>
      _message('exportApkStorageAccessTitle');

  String exportApkStorageAccess(String location) =>
      _message('exportApkStorageAccess', {'location': location});

  String get exportApkStorageEstimateTitle =>
      _message('exportApkStorageEstimateTitle');

  String exportApkStorageEstimate(
    String location,
    String required,
    String available,
  ) => _message('exportApkStorageEstimate', {
    'location': location,
    'required': required,
    'available': available,
  });

  String get exportApkStorageEstimateLoading =>
      _message('exportApkStorageEstimateLoading');

  String get exportApkStorageEstimateUnavailable =>
      _message('exportApkStorageEstimateUnavailable');

  String get exportApkStorageBrowser => _message('exportApkStorageBrowser');

  String get exportApkStorageBrowserQuotaNotice =>
      _message('exportApkStorageBrowserQuotaNotice');

  String exportApkStorageSystemInfo(String detail) =>
      _message('exportApkStorageSystemInfo', {'detail': detail});
  String get exportApkFailureTitle => _message('exportApkFailureTitle');

  String get exportApkActionFailureTitle =>
      _message('exportApkActionFailureTitle');

  String get exportApkStorageFailureBody =>
      _message('exportApkStorageFailureBody');

  String get exportApkStorageShortageBody =>
      _message('exportApkStorageShortageBody');

  String get exportApkFilesPreserved => _message('exportApkFilesPreserved');

  String get exportApkFailureRequired => _message('exportApkFailureRequired');

  String get exportApkFailurePreviousAvailable =>
      _message('exportApkFailurePreviousAvailable');

  String get exportApkFailureCurrentAvailable =>
      _message('exportApkFailureCurrentAvailable');

  String get exportApkFailureUnavailable =>
      _message('exportApkFailureUnavailable');

  String get exportApkTechnicalDetails => _message('exportApkTechnicalDetails');

  String get exportApkCopyDiagnostics => _message('exportApkCopyDiagnostics');

  String get exportApkDiagnosticsCopied =>
      _message('exportApkDiagnosticsCopied');

  String get exportApkDiagnosticsCopyFailed =>
      _message('exportApkDiagnosticsCopyFailed');

  String exportApkFailureLocation(String location) =>
      _message('exportApkFailureLocation', {'location': location});

  String get exportApkOutputModeTitle => _message('exportApkOutputModeTitle');

  String get exportApkOutputBrowser => _message('exportApkOutputBrowser');

  String get exportApkOutputLocal => _message('exportApkOutputLocal');

  String get exportApkOutputLocalNotice =>
      _message('exportApkOutputLocalNotice');

  String get exportApkErrorOutputExists =>
      _message('exportApkErrorOutputExists');

  String get exportApkErrorInvalidOutputName =>
      _message('exportApkErrorInvalidOutputName');

  String get exportApkStorageBrowserRemaining =>
      _message('exportApkStorageBrowserRemaining');

  String get exportApkStoragePreviousBrowserRemaining =>
      _message('exportApkStoragePreviousBrowserRemaining');

  String get exportApkStorageActualAvailable =>
      _message('exportApkStorageActualAvailable');

  String get exportApkStorageStaticQuotaNotice =>
      _message('exportApkStorageStaticQuotaNotice');

  String get exportApkStorageLocal => _message('exportApkStorageLocal');

  String exportApkLocalSuccessMessage(
    String file, {
    bool bindingPatchApplied = true,
  }) => _message('exportApkLocalSuccessMessage', {
    'file': file,
    'bindingNotice': bindingPatchApplied
        ? exportApkBindingAppliedNotice
        : exportApkBindingNotAppliedNotice,
  });
}
