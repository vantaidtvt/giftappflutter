import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:gift_app/models/api_input.dart';
import 'package:gift_app/models/api_result.dart';
import 'package:gift_app/models/base_union_members.dart';
import 'package:gift_app/models/error_code.dart';
import 'package:gift_app/models/union_program_member_list.dart';
import 'package:intl/intl.dart';
import '../models/base_program.dart';
import '../models/base_gift_code.dart';
import '../models/gift_status.dart';
import '../models/login_base_infor.dart';
import '../services/api_service.dart';

// Giả định bạn có biến global loginBaseInfor (đã dùng ở login)
//final loginBaseInfor = LoginBaseInfor();

final isByUser = loginBaseInfor.queryByUserID;

class GiftForm extends StatefulWidget {
  const GiftForm({super.key});

  @override
  State<GiftForm> createState() => _GiftFormState();
}

class _GiftFormState extends State<GiftForm> {
  BaseProgram? selectedProgram;
  BaseGiftCode? selectedGift;
  bool getGiftByOtherUser = false;

  final inputController = TextEditingController();
  final supportController = TextEditingController();
  final FocusNode focusSupport = FocusNode();
  final FocusNode focusInput = FocusNode();

  String resultMessage = '';
  Color resultColor = Colors.transparent;
  IconData resultIcon = Icons.info_outline;
  String resultImage = '';

  List<GiftStatus> giftStatusList = [];

  @override
  void dispose() {
    inputController.dispose();
    supportController.dispose();
    focusSupport.dispose();
    focusInput.dispose();
    super.dispose();
  }

  /*
  void onProgramChanged(BaseProgram? value) {
    setState(() {
      selectedProgram = value;
      selectedGift = null;
      resultMessage = '';
      giftStatusList.clear();
    });
  }
  */

  void onGiftChanged(BaseGiftCode? value) {
    setState(() {
      selectedGift = value;
      resultMessage = '';
      giftStatusList.clear();
    });
  }

  void onToggleGetByOther(bool val) {
    setState(() {
      getGiftByOtherUser = val;
      supportController.text = ''; // ✅ reset nội dung

      // ✅ focus đúng ô nhập
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          if (getGiftByOtherUser) {
            FocusScope.of(context).requestFocus(focusSupport);
          } else {
            FocusScope.of(context).requestFocus(focusInput);
          }
        }
      });
    });
  }

  Future<void> onPressOK() async {
    try {
      setState(() {
        resultColor = Colors.white;
        resultMessage = '';
        resultIcon = Icons.hourglass_top;
        giftStatusList.clear();
      });

      // --------------------
      // 1. Xác định action
      // --------------------
      String action = 'UpdateUnionProgramMemberList';

      // --------------------
      // 2. Chuẩn bị biến
      // --------------------
      final apiInput = await ApiInput.create(
        baseUnionMember: loginBaseInfor.agency,
      );
      final getGiftUnion = BaseUnionMembers();
      final unionProgramMemberList = UnionProgramMemberList();

      // --------------------
      // 3. Xử lý nhập
      // --------------------
      if (loginBaseInfor.queryByUserID) {
        // --- nhập mã nhân viên ---
        final userCode = inputController.text.trim();
        if (userCode.isEmpty) {
          await showDialog(
            context: context,
            builder: (_) => const AlertDialog(
              title: Text('Error'),
              content: Text('Chưa nhập mã thẻ nhận quà'),
            ),
          );
          return;
        }

        if (getGiftByOtherUser && supportController.text.trim().isEmpty) {
          await showDialog(
            context: context,
            builder: (_) => const AlertDialog(
              title: Text('Error'),
              content: Text('Chưa nhập mã thẻ NHẬN HỘ'),
            ),
          );
          return;
        }

        getGiftUnion.userID = userCode;
        if (getGiftByOtherUser) {
          unionProgramMemberList.supportGetBy = supportController.text.trim();
        }

        inputController.clear();
        action += 'ByUserID';
      } else {
        // --- nhập mã thẻ ---
        final cardInput = inputController.text.trim();
        if (cardInput.isEmpty) {
          await showDialog(
            context: context,
            builder: (_) => const AlertDialog(
              title: Text('Error'),
              content: Text('Chưa quét thẻ người nhận quà'),
            ),
          );
          return;
        }

        if (getGiftByOtherUser && supportController.text.trim().isEmpty) {
          await showDialog(
            context: context,
            builder: (_) => const AlertDialog(
              title: Text('Error'),
              content: Text('Chưa quét thẻ người NHẬN HỘ'),
            ),
          );
          return;
        }

        try {
          if (cardInput.length == 10) {
            getGiftUnion.cardNo = cardInput;
            getGiftUnion.cardID = int.parse(
              cardInput,
            ).toRadixString(16).padLeft(8, '0').toUpperCase();
          } else {
            getGiftUnion.cardID = cardInput;
            getGiftUnion.cardNo = int.parse(
              cardInput,
              radix: 16,
            ).toString().padLeft(10, '0');
          }
        } catch (e) {
          await showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Exception'),
              content: Text('Mã thẻ: $cardInput có lỗi: $e'),
            ),
          );
          inputController.clear();
          return;
        }

        inputController.clear();
        action += 'ByCard';
      }

      // --------------------
      // 4. Kiểm tra chương trình
      // --------------------
      if (selectedProgram == null) {
        await showDialog(
          context: context,
          builder: (_) => const AlertDialog(
            title: Text('Error'),
            content: Text('Vui lòng chọn chương trình trước'),
          ),
        );
        return;
      }

      if (!loginBaseInfor.pConfirm) {
        final confirmed = await confirmProgramPassword();
        if (!confirmed) return;
      }

      // --------------------
      // 5. Kiểm tra quà
      // --------------------
      if (selectedGift == null) {
        await showDialog(
          context: context,
          builder: (_) => const AlertDialog(
            title: Text('Error'),
            content: Text('Vui lòng chọn loại quà trước'),
          ),
        );
        return;
      }

      // --------------------
      // 6. Chuẩn bị json1 & json2
      // --------------------
      unionProgramMemberList.programId = selectedProgram!.id;
      unionProgramMemberList.giftId = selectedGift!.id;
      unionProgramMemberList.giftName = selectedGift!.giftName;
      if (getGiftByOtherUser) {
        unionProgramMemberList.supportGetBy = supportController.text.trim();
      }

      apiInput.json1 = getGiftUnion;
      apiInput.json2 = unionProgramMemberList;

      // --------------------
      // 7. Gọi API
      // --------------------
      try {
        final apiResult = await ApiService.postAsJsonAsync(apiInput, action);

        // --------------------
        // 8. Xử lý kết quả
        // --------------------
        await caseResult(apiResult);
      } catch (e) {
        setState(() {
          resultMessage = 'Lỗi kết nối: $e';
          resultColor = Colors.red;
          resultIcon = Icons.error;
        });
      }
    } catch (e) {
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Exception'),
          content: Text('Lỗi: $e'),
        ),
      );
    } finally {
      // ✅ Sau khi xử lý xong → focus lại ô nhập chính
      WidgetsBinding.instance.addPostFrameCallback((_) {
        FocusScope.of(context).requestFocus(focusInput);
      });
    }
  }

  Future<void> caseResult(ApiResult apiResult) async {
    int soundValue = 1; // 1: OK, 2: Cảnh báo, 3: Lỗi, 4: Neutral
    setState(() {
      resultMessage = '';
      giftStatusList.clear();
    });

    final List<GiftStatus> gList = [];

    // 🌈 Xử lý theo ErrorCode
    switch (apiResult.result) {
      case ErrorCode.Exception:
        soundValue = 3;
        resultMessage =
            "[Lỗi] Kết Nối Mạng, vui lòng thử lại. ${apiResult.message ?? ''}";
        resultColor = Colors.red;
        break;

      case ErrorCode.CardNotExist:
        soundValue = 3;
        resultMessage = "[Lỗi] Thẻ không tồn tại.";
        resultColor = Colors.red;
        break;

      case ErrorCode.DoubleAccount:
        soundValue = 3;
        resultMessage = "[Lỗi] Tồn tại 2 người trùng dữ liệu thẻ.";
        resultColor = Colors.red;
        break;

      default:
        // Json1: thông tin người
        final baseUnionMembers = BaseUnionMembers.fromJson(apiResult.json1);
        // Json2: danh sách quà
        final List<UnionProgramMemberList> gifts = (apiResult.json2 as List)
            .map((e) => UnionProgramMemberList.fromJson(e))
            .toList();

        // Server Time
        final DateTime serverTime = DateTime.parse(
          apiResult.json3.toString(),
        ).toLocal();

        // Chuyển UsedTime về local
        for (var obj in gifts) {
          if (obj.usedTime != null) {
            obj.usedTime = DateTime.parse(obj.usedTime.toString()).toLocal();
          }
        }

        // Hiển thị thông tin người
        resultMessage =
            "Mã thẻ: ${baseUnionMembers.userID} - Tên: ${baseUnionMembers.userName} - BP: ${baseUnionMembers.deptID} - SN: ${baseUnionMembers.birthDay != null ? DateFormat('dd/MM/yyyy').format(baseUnionMembers.birthDay!) : '--'}";

        // Phân loại kết quả
        switch (apiResult.result) {
          case ErrorCode.HaveNullGiftID:
            resultMessage +=
                " => Có quà không xác định, vui lòng chọn quà chính xác.";
            resultColor = Colors.red;
            soundValue = 3;
            break;

          case ErrorCode.NoGiftWithThisProgram:
            gList.add(
              GiftStatus(
                id: '',
                giftName: '',
                image: 'r.png',
                qty: 'SL:0',
                other: 'Chi tiết: Không có quà cho chương trình này',
              ),
            );
            soundValue = 3;
            break;

          case ErrorCode.HaveGotGift:
            for (var obj in gifts) {
              final supportGetBy = obj.supportGetBy != null
                  ? ", Ng nhận hộ: ${obj.supportGetBy}"
                  : "";
              if (obj.usedTime != null &&
                  obj.usedTime!
                      .add(const Duration(minutes: 5))
                      .isAfter(serverTime)) {
                // Vàng
                gList.add(
                  GiftStatus(
                    id: obj.giftId.toString(),
                    giftName: obj.giftName,
                    qty: "SL:${obj.giftQty}",
                    image: 'y.png',
                    other:
                        "Chi tiết: Đã quẹt <5 phút - Máy: ${obj.usedAtAgency}, Time: ${obj.usedTime} $supportGetBy",
                    note: obj.note,
                  ),
                );
                if (soundValue < 2) soundValue = 2;
              } else {
                // Đỏ
                gList.add(
                  GiftStatus(
                    id: obj.giftId.toString(),
                    giftName: obj.giftName,
                    qty: "SL:${obj.giftQty}",
                    image: 'r.png',
                    other:
                        "Chi tiết: Nghi quẹt lần 2 - Máy: ${obj.usedAtAgency}, Time: ${obj.usedTime} $supportGetBy",
                    note: obj.note,
                  ),
                );
                if (soundValue < 3) soundValue = 3;
              }
            }
            break;

          case ErrorCode.NotGetGift:
            gList.add(
              GiftStatus(
                id: gifts.first.giftId.toString(),
                giftName: gifts.first.giftName,
                image: 'n.png',
                qty: "SL:${gifts.first.giftQty}",
                other: "Chi tiết: Quà chưa nhận không được trả lại.",
              ),
            );
            soundValue = 3;
            break;

          case ErrorCode.Success:
            if (apiResult.action == 'UpdateUnionProgramMemberListByUserID' ||
                apiResult.action == 'UpdateUnionProgramMemberListByCard') {
              for (var obj in gifts) {
                final supportGetBy = obj.supportGetBy != null
                    ? ", Ng nhận hộ: ${obj.supportGetBy}"
                    : "";
                gList.add(
                  GiftStatus(
                    id: obj.giftId.toString(),
                    giftName: obj.giftName,
                    qty: "SL:${obj.giftQty}",
                    image: 'g.png',
                    other:
                        "Chi tiết: OK, Time: ${serverTime.toString()} $supportGetBy",
                    note: obj.note,
                  ),
                );
              }
              soundValue = 1;
            }
            break;

          default:
            resultMessage =
                "Kết quả: [${apiResult.result}] chưa cài đặt, liên hệ nhà phát triển.";
            resultColor = Colors.red;
            soundValue = 3;
            break;
        }
        break;
    }

    // 🎯 Cập nhật UI
    setState(() {
      giftStatusList = gList;
    });

    // 🔊 Phát âm thanh + đặt icon/màu
    await playMess(soundValue, resultMessage);
  }

  Future<void> playMess(int errorCase, String message) async {
    switch (errorCase) {
      case 1:
        //resultImage = 'assets/images/g.png';
        resultColor = Colors.green;
        resultIcon = Icons.check_circle;
        break;
      case 2:
        //resultImage = 'assets/images/y.png';
        resultColor = Colors.orange;
        resultIcon = Icons.warning;
        break;
      case 3:
        //resultImage = 'assets/images/r.png';
        resultColor = Colors.red;
        resultIcon = Icons.cancel;
        break;
      case 4:
        resultImage = 'assets/images/n.png';
        resultColor = Colors.blue;
        resultIcon = Icons.info;
        break;
    }

    resultMessage = message;
    setState(() {});

    // ✅ Phát âm thanh
    final player = AudioPlayer();
    switch (errorCase) {
      case 1:
        await player.play(AssetSource('audio/ding.mp3'));
        break;
      case 2:
        await player.play(AssetSource('audio/warning.mp3'));
        break;
      case 3:
        await player.play(AssetSource('audio/wrong_answer.mp3'));
        break;
      case 4:
        await player.play(AssetSource('audio/finish_chump.mp3'));
        break;
    }
  }

  Future<void> onProgramChanged(BaseProgram? value) async {
    setState(() {
      selectedProgram = value;
      selectedGift = null;
      resultMessage = '';
      giftStatusList.clear();
      resultColor = Colors.transparent;
      resultIcon = Icons.info_outline;
      resultImage = '';
    });

    // ✅ Reset xác nhận mật khẩu
    loginBaseInfor.pConfirm = false;

    // ✅ Nếu chỉ có 1 chương trình → tự xác nhận
    if ((loginBaseInfor.pList?.length ?? 0) == 1) {
      loginBaseInfor.pConfirm = true;
    } else {
      // ✅ Mở dialog nhập mật khẩu chương trình
      final confirmed = await confirmProgramPassword();
      if (!confirmed) return;
    }

    // ✅ Gọi API lấy danh sách quà
    final apiInput = await ApiInput.create();
    apiInput.baseUnionMember = loginBaseInfor.agency;
    apiInput.json1 = value;

    try {
      final apiResult = await ApiService.postAsJsonAsync(
        apiInput,
        'GetBaseGiftCode',
      );

      if (apiResult.result == ErrorCode.Exception || apiResult.json1 == null) {
        setState(() {
          resultMessage =
              'Lỗi kết nối, vui lòng thử lại. ${apiResult.message ?? ''}';
          resultColor = Colors.red;
          resultIcon = Icons.error;
        });
        return;
      }

      // ✅ Parse danh sách quà
      final giftList = (apiResult.json1 as List)
          .map((e) => BaseGiftCode.fromJson(e as Map<String, dynamic>))
          .toList();

      loginBaseInfor.gList = giftList;

      setState(() {
        resultMessage = apiResult.json2?.toString() ?? '';
        resultColor = Colors.green;
        resultIcon = Icons.check_circle;
      });
    } catch (e) {
      setState(() {
        resultMessage = 'Lỗi xử lý: $e';
        resultColor = Colors.red;
        resultIcon = Icons.error;
      });
    }
  }

  Future<bool> confirmProgramPassword() async {
    final controller = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xác nhận mật khẩu chương trình'),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Mật khẩu'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              final password = controller.text.trim();
              if (password.isEmpty) return;

              // ✅ So sánh với mật khẩu đã có
              if (selectedProgram?.password == password) {
                loginBaseInfor.pConfirm = true;
                Navigator.pop(context, true);
              } else {
                resultMessage = 'Sai mật khẩu chương trình';
                resultColor = Colors.red;
                resultIcon = Icons.cancel;
                if (mounted) setState(() {}); // cập nhật UI nếu cần
                Navigator.pop(context, false);
              }
            },
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );

    // ✅ Xử lý UI sau khi dialog đóng
    if (confirmed == true) {
      loginBaseInfor.pConfirm = true;
    } else {
      resultMessage = 'Sai mật khẩu chương trình';
      resultColor = Colors.red;
      resultIcon = Icons.cancel;
      if (mounted) setState(() {}); // ✅ gọi setState ở đúng context
    }

    return confirmed ?? false;
  }

  Widget buildGiftTile(GiftStatus g) {
    Color color;
    IconData icon;
    switch (g.image) {
      case 'g.png':
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case 'y.png':
        color = Colors.orange;
        icon = Icons.warning_amber;
        break;
      case 'r.png':
        color = Colors.red;
        icon = Icons.cancel;
        break;
      case 'n.png':
        color = Colors.blueGrey;
        icon = Icons.info;
        break;
      default:
        color = Colors.grey;
        icon = Icons.help_outline;
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          '${g.giftName ?? ''} ${g.qty != null && g.qty!.isNotEmpty ? '(${g.qty})' : ''}',
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if ((g.other ?? '').isNotEmpty) Text(g.other!),
            if ((g.note ?? '').isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Ghi chú: ${g.note!}',
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
              ),
          ],
        ),
        trailing: (g.id ?? '').isNotEmpty ? Text('#${g.id}') : null,
        tileColor: color.withOpacity(0.06),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isByUser = loginBaseInfor.queryByUserID;
    final programs = loginBaseInfor.pList ?? [];
    final gifts = loginBaseInfor.gList ?? [];

    return Padding(
      padding: const EdgeInsets.all(5),
      child: Column(
        children: [
          // 🔹 KHU CHỌN CHƯƠNG TRÌNH & QUÀ
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                DropdownButtonFormField<BaseProgram>(
                  initialValue: selectedProgram,
                  items: programs.map((p) {
                    return DropdownMenuItem<BaseProgram>(
                      value: p,
                      child: Text(p.programName ?? 'Chương trình'),
                    );
                  }).toList(),
                  onChanged: onProgramChanged,
                  decoration: const InputDecoration(
                    labelText: 'Chương trình',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 7),
                DropdownButtonFormField<BaseGiftCode>(
                  initialValue: selectedGift,
                  items: gifts.map((g) {
                    return DropdownMenuItem<BaseGiftCode>(
                      value: g,
                      child: Text(g.giftName ?? 'Quà'),
                    );
                  }).toList(),
                  onChanged: onGiftChanged,
                  decoration: const InputDecoration(
                    labelText: 'Quà',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 7),

          // 🔹 KHU NHẬP THÔNG TIN
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                if (isByUser) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Nhận hộ', style: TextStyle(fontSize: 14)),
                          Text(
                            getGiftByOtherUser ? 'Đang bật' : 'Đang tắt',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      Switch(
                        value: getGiftByOtherUser,
                        onChanged: onToggleGetByOther,
                        materialTapTargetSize: MaterialTapTargetSize
                            .shrinkWrap, // ✅ giảm vùng chạm
                      ),
                    ],
                  ),
                  if (getGiftByOtherUser)
                    TextField(
                      controller: supportController,
                      focusNode: focusSupport,
                      //textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Mã thẻ người nhận hộ',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) {
                        FocusScope.of(context).requestFocus(focusInput);
                      },
                    ),
                  const SizedBox(height: 7),
                ],
                TextField(
                  controller: inputController,
                  focusNode: focusInput,
                  decoration: InputDecoration(
                    labelText: isByUser
                        ? 'Nhập mã nhân viên nhận quà'
                        : 'Quẹt thẻ nhận quà',
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => onPressOK(),
                ),
                const SizedBox(height: 7),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: onPressOK,
                    icon: const Icon(Icons.check_circle),
                    label: const Text('OK'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(120, 40),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 7),

          // 🔹 KHU HIỂN THỊ KẾT QUẢ
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(resultIcon, color: resultColor, size: 40),
                const SizedBox(width: 10),
                if (resultImage.isNotEmpty)
                  Image.asset(
                    resultImage,
                    width: 28,
                    height: 28,
                    fit: BoxFit.contain,
                  ),
                if (resultImage.isNotEmpty) const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    resultMessage.isEmpty ? '...' : resultMessage,
                    style: TextStyle(
                      color: resultColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: giftStatusList.isEmpty
                ? const Center(child: Text('Chưa có dữ liệu hiển thị'))
                : ListView.builder(
                    itemCount: giftStatusList.length,
                    itemBuilder: (ctx, i) => buildGiftTile(giftStatusList[i]),
                  ),
          ),
        ],
      ),
    );
  }
}
