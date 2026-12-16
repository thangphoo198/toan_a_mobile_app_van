import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../state/language_provider.dart';

extension AppTranslation on String {
  String tr(BuildContext context) => context.read<LanguageProvider>().isEnglish
      ? (_english[this] ?? this)
      : this;
}

const _english = <String, String>{
  "Ngôn Ngữ": "Language",
  "Thông Tin Cá Nhân": "Personal Information",
  "Số điện thoại": "Phone number",
  "Chưa cập nhật": "Not provided",
  "Giao Diện": "Appearance",
  "Sáng": "Light",
  "Tối": "Dark",
  "Hệ thống": "System",
  "Thông Tin App": "About",
  "Phiên bản": "Version",
  "Đăng Xuất": "Log Out",
  "Đăng xuất?": "Log out?",
  "Bạn sẽ cần đăng nhập lại để tiếp tục sử dụng.":
      "You will need to log in again to continue.",
  "Quản Lý Van": "Valves",
  "Tài Khoản": "Account",
  "Chưa chọn van": "No valve selected",
  "Giám Sát": "Monitor",
  "Cài Đặt": "Settings",
  "Hệ Thống": "System",
  "ĐANG KẾT NỐI": "CONNECTING",
  "MẤT KẾT NỐI": "DISCONNECTED",
  "KẾT NỐI": "CONNECT",
  "Ngắt kết nối Bluetooth?": "Disconnect Bluetooth?",
  "Ngắt & Chuyển Van": "Disconnect & Switch",
  "Hủy": "Cancel",
  "Huỷ": "Cancel",
  "Đồng ý": "Confirm",
  "Chưa chọn van nào.\nVào tab \"Quản Lý Van\" để chọn 1 van.":
      "No valve selected.\nOpen the Valves tab to select a valve.",
  "Đăng Nhập": "Log In",
  "Tạo Tài Khoản": "Create Account",
  "Tên đăng nhập hoặc SĐT": "Username or phone number",
  "Mật khẩu": "Password",
  "Tên đăng nhập (≥3 ký tự)": "Username (≥3 characters)",
  "Họ và tên": "Full name",
  "Email (tuỳ chọn)": "Email (optional)",
  "Mật khẩu (≥6 ký tự)": "Password (≥6 characters)",
  "Nhập lại mật khẩu": "Confirm password",
  "Vui lòng nhập đầy đủ tên đăng nhập/SĐT và mật khẩu.":
      "Please enter your username/phone number and password.",
  "Đăng nhập thất bại.": "Login failed.",
  "Tên đăng nhập phải từ 3 ký tự trở lên.":
      "Username must contain at least 3 characters.",
  "Tên đăng nhập chỉ được chứa chữ, số, dấu . _ -":
      "Username may contain only letters, numbers, . _ -",
  "Vui lòng nhập họ và tên.": "Please enter your full name.",
  "Số điện thoại không hợp lệ (vd: 0912345678).":
      "Invalid phone number (e.g. 0912345678).",
  "Mật khẩu phải từ 6 ký tự trở lên.":
      "Password must contain at least 6 characters.",
  "Mật khẩu nhập lại không khớp.": "Passwords do not match.",
  "Tạo tài khoản thất bại.": "Account creation failed.",
  "Thêm Van Mới": "Add New Valve",
  "Mã van (vd: VAN-01)": "Valve code (e.g. VAN-01)",
  "MQTT Topic Prefix (vd: van_E6EBAC)": "MQTT Topic Prefix (e.g. van_E6EBAC)",
  "Tên hiển thị (tuỳ chọn)": "Display name (optional)",
  "Model van (tuỳ chọn)": "Valve model (optional)",
  "Thêm": "Add",
  "Thêm Van": "Add Valve",
  "Ghép nối qua Bluetooth": "Pair via Bluetooth",
  "Nhập mã van thủ công": "Enter valve code manually",
  "Dùng khi đã biết mã van và MQTT prefix":
      "Use when you know the valve code and MQTT prefix",
  "Tự nhận mã van, cài WiFi trực tiếp từ điện thoại - không cần biết trước mã van":
      "Detect the valve code and set up WiFi from your phone",
  "Vui lòng nhập đủ mã van và MQTT prefix.":
      "Please enter the valve code and MQTT prefix.",
  "Không thêm được van.": "Could not add valve.",
  "Xoá van?": "Delete valve?",
  "Rời khỏi van?": "Leave valve?",
  "Chỉ xem": "View only",
  "Đang quét": "Scanning",
  "Đang chạy": "Running",
  "Thu hồi chia sẻ?": "Revoke access?",
  "Đang chia sẻ với": "Shared with",
  "Chưa chia sẻ cho ai.": "Not shared yet.",
  "Chia sẻ cho người mới": "Share with someone",
  "Tên đăng nhập hoặc số điện thoại": "Username or phone number",
  "Cho phép Điều khiển (mở/đóng, chuyển vị trí)":
      "Allow control (open/close, change position)",
  "Cho phép Cài đặt (WiFi, hẹn giờ, cập nhật firmware...)":
      "Allow settings (WiFi, timers, firmware updates...)",
  "Đóng": "Close",
  "Chia Sẻ": "Share",
  "🔄 Cập Nhật": "🔄 Update",
  "Quên mật khẩu?": "Forgot password?",
  "Đã đặt lại mật khẩu. Vui lòng đăng nhập bằng mật khẩu mới.":
      "Password reset. Please log in with your new password.",
  "Về đăng nhập": "Back to login",
  "Nếu thông tin khớp tài khoản, mã OTP sẽ được gửi tới email đã đăng ký. Mã có hiệu lực 10 phút. Kiểm tra cả thư rác.": "If the details match an account, an OTP will be sent to its registered email. It expires in 10 minutes. Check your spam folder too.",
  "Nhập tên đăng nhập hoặc SĐT và email đã đăng ký để nhận mã đặt lại mật khẩu. Nếu chưa có email, hãy liên hệ quản trị viên.": "Enter your username or phone number and registered email to receive a password reset code. If you have no registered email, contact your administrator.",
  "Vui lòng nhập tên đăng nhập hoặc SĐT.":
      "Please enter your username or phone number.",
  "Email đã đăng ký": "Registered email",
  "Vui lòng nhập email hợp lệ.": "Please enter a valid email address.",
  "Mã OTP (6 số)": "OTP code (6 digits)",
  "Nhập đủ 6 số OTP.": "Enter all 6 OTP digits.",
  "Mật khẩu mới (ít nhất 8 ký tự)": "New password (at least 8 characters)",
  "Hiện mật khẩu": "Show password",
  "Ẩn mật khẩu": "Hide password",
  "Mật khẩu mới phải từ 8 ký tự.":
      "New password must contain at least 8 characters.",
  "Đặt lại mật khẩu": "Reset password",
  "Gửi mã OTP": "Send OTP",
  "Gửi lại mã": "Resend code",
  "Sửa thông tin tài khoản": "Edit account details",
  "Máy chủ chưa hỗ trợ khôi phục mật khẩu.":
      "Password recovery is not yet available on the server.",
  "Không gửi được mã. Vui lòng thử lại.":
      "Could not send code. Please try again.",
  "Phản hồi máy chủ không hợp lệ.": "Invalid server response.",
  "Không đặt lại được mật khẩu.": "Could not reset password.",
  "Không kết nối được tới máy chủ. Thử lại sau.":
      "Could not connect to the server. Please try again later.",
  "Mã OTP không đúng, đã hết hạn hoặc đã dùng. Vui lòng yêu cầu mã mới.": "The OTP is incorrect, expired or already used. Please request a new code.",
  "Vui lòng chờ 60 giây; tối đa 5 yêu cầu mỗi giờ.":
      "Please wait 60 seconds; maximum 5 requests per hour.",
  "Chưa gửi được email. Vui lòng thử lại sau.":
      "Could not send email. Please try again later.",
};
