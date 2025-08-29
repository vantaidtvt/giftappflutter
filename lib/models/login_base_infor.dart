import 'base_union_members.dart';
import 'base_program.dart';
import 'base_gift_code.dart';

class LoginBaseInfor {
  String version;
  String defaultApiUrl;
  String apiUrl;

  BaseUnionMembers? agency;
  int permission;
  bool useProxy;
  DateTime? sessionFinishTime;
  int sessionDays;
  bool isLive;
  String? userID;
  String? userName;
  String? serverIP;
  String? signalRServerIP;
  List<BaseProgram>? pList;
  List<BaseGiftCode>? gList;
  bool queryByUserID;
  bool updateCardInfodOnHand;
  bool getGiftByOtherUser;
  int needConfirmProgramCode;
  String? pPassword;
  bool pConfirm;
  String? tmpUserID;

  LoginBaseInfor({
    this.version = "3.1",
    this.defaultApiUrl = "http://congdoan.tk/Api/Api/",
    this.apiUrl = "http://congdoan.tk/Api/Api/",
    this.agency,
    this.permission = 0,
    this.useProxy = false,
    this.sessionFinishTime,
    this.sessionDays = 5,
    this.isLive = false,
    this.userID,
    this.userName,
    this.serverIP,
    this.signalRServerIP,
    this.pList,
    this.gList,
    this.queryByUserID = false,
    this.updateCardInfodOnHand = false,
    this.getGiftByOtherUser = false,
    this.needConfirmProgramCode = 0,
    this.pPassword,
    this.pConfirm = false,
    this.tmpUserID,
  });
}
