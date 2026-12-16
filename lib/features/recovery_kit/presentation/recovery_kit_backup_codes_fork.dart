/// Whether the recovery kit offers to include the two-factor backup codes.
///
/// It cannot: the server keeps backup codes only as hashes and does not list them, so there are no
/// codes to put in the kit. New codes are shown once, when they are made.
bool get forkRecoveryKitCanIncludeBackupCodes => false;
