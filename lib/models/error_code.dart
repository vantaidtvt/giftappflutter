enum ErrorCode {
  Success, // 0000
  // Login Status
  StopVersion,
  PasswordWrong,
  AccountNotExist,
  NoPermission,
  WrongDomain,

  // Get Gift error
  DoubleAccount,
  CardNotExist,
  HaveNullGiftID,
  NoGiftWithThisProgram,
  ThisGiftNotSetForUser,
  HaveGotGift,
  HaveUpper1Gift,
  NotGetGift,
  NeedConfirm,

  Exception, // 9999
}

ErrorCode parseErrorCode(int code) {
  switch (code) {
    case 0:
      return ErrorCode.Success;
    case 1:
      return ErrorCode.StopVersion;
    case 2:
      return ErrorCode.PasswordWrong;
    case 3:
      return ErrorCode.AccountNotExist;
    case 4:
      return ErrorCode.NoPermission;
    case 5:
      return ErrorCode.WrongDomain;
    case 6:
      return ErrorCode.DoubleAccount;
    case 7:
      return ErrorCode.CardNotExist;
    case 8:
      return ErrorCode.HaveNullGiftID;
    case 9:
      return ErrorCode.NoGiftWithThisProgram;
    case 10:
      return ErrorCode.ThisGiftNotSetForUser;
    case 11:
      return ErrorCode.HaveGotGift;
    case 12:
      return ErrorCode.HaveUpper1Gift;
    case 13:
      return ErrorCode.NotGetGift;
    case 14:
      return ErrorCode.NeedConfirm;
    case 9999:
      return ErrorCode.Exception;
    default:
      return ErrorCode.Exception;
  }
}

ErrorCode parseErrorCodeFromString(String? code) {
  switch (code) {
    case 'Success':
      return ErrorCode.Success;
    case 'StopVersion':
      return ErrorCode.StopVersion;
    case 'PasswordWrong':
      return ErrorCode.PasswordWrong;
    case 'AccountNotExist':
      return ErrorCode.AccountNotExist;
    case 'NoPermission':
      return ErrorCode.NoPermission;
    case 'WrongDomain':
      return ErrorCode.WrongDomain;
    case 'DoubleAccount':
      return ErrorCode.DoubleAccount;
    case 'CardNotExist':
      return ErrorCode.CardNotExist;
    case 'HaveNullGiftID':
      return ErrorCode.HaveNullGiftID;
    case 'NoGiftWithThisProgram':
      return ErrorCode.NoGiftWithThisProgram;
    case 'ThisGiftNotSetForUser':
      return ErrorCode.ThisGiftNotSetForUser;
    case 'HaveGotGift':
      return ErrorCode.HaveGotGift;
    case 'HaveUpper1Gift':
      return ErrorCode.HaveUpper1Gift;
    case 'NotGetGift':
      return ErrorCode.NotGetGift;
    case 'NeedConfirm':
      return ErrorCode.NeedConfirm;
    case 'Exception':
      return ErrorCode.Exception;
    default:
      return ErrorCode.Exception;
  }
}
