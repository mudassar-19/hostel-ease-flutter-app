import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/main_dashboard_prelogin.dart';
import 'screens/login_admin_screen.dart';
import 'screens/login_user_screen.dart';
import 'screens/main_dashboard_user.dart';
import 'screens/main_dashboard_admin.dart';
import 'screens/mess_menu_screen.dart';
import 'screens/file_complaint_screen.dart';
import 'screens/info_display_screen.dart';
import 'screens/other_mates_link_screen.dart';
import 'screens/expense_division_screen.dart';
import 'screens/room_notices_screen.dart';
import 'screens/resident_info_screen.dart';
import 'screens/upload_notices_screen.dart';
import 'screens/check_complaints_screen.dart';
import 'screens/mess_updatation_screen.dart';
import 'screens/notice_detail_screen.dart';
import 'screens/resident_detail_screen.dart';
import 'screens/complaint_detail_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/change_password_screen.dart';
import 'screens/manage_admins_screen.dart';
import 'screens/manage_residents_screen.dart';
import 'screens/create_resident_account_screen.dart';
import 'screens/create_admin_account_screen.dart';
import 'screens/resident_settings_screen.dart';
import 'screens/admin_settings_screen.dart';
import 'screens/past_residents_screen.dart';
import 'screens/edit_admin_screen.dart';
import 'screens/resident_complaint_screen.dart';
import 'screens/view_notices_admin.dart';

class AppRoutes {
  static const String splash = '/';
  static const String mainDashboardPreLogin = '/main_dashboard_prelogin';
  static const String loginAdmin = '/login_admin';
  static const String loginUser = '/login_user';
  static const String mainDashboardUser = '/main_dashboard_user';
  static const String mainDashboardAdmin = '/main_dashboard_admin';
  static const String messMenu = '/mess_menu';
  static const String fileComplaint = '/file_complaint';
  static const String infoDisplay = '/info_display';
  static const String otherMatesLink = '/other_mates_link';
  static const String expenseDivision = '/expense_division';
  static const String roomNotices = '/room_notices';
  static const String residentInfo = '/resident_info';
  static const String uploadNotices = '/upload_notices';
  static const String checkComplaints = '/check_complaints';
  static const String messUpdatation = '/mess_updatation';
  static const String residentSettings = '/resident_settings';
  static const String adminSettings = '/admin_settings';
  static const String noticeDetail = '/notice_detail';
  static const String residentDetail = '/resident_detail';
  static const String complaintDetail = '/complaint_detail';
  static const String editProfile = '/edit_profile';
  static const String changePassword = '/change_password';
  static const String createResidentAccount = '/create_resident_account';
  static const String createAdminAccount = '/create_admin_account';
  static const String manageResidents = '/manage_residents';
  static const String manageAdmins = '/manage_admins';
  static const String pastResidents = '/past_residents';
  static const String editAdmin = '/edit_admin';
  static const residentComplaints = '/resident-complaints';
  static const adminNotices = '/admin-notices';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      splash: (context) => const SplashScreen(),
      mainDashboardPreLogin: (context) => const MainDashboardPreLogin(),
      loginAdmin: (context) => const LoginAdminScreen(),
      loginUser: (context) => const LoginUserScreen(),
      mainDashboardUser: (context) => const MainDashboardUser(),
      mainDashboardAdmin: (context) => const MainDashboardAdmin(),
      messMenu: (context) => const MessMenuScreen(),
      fileComplaint: (context) => const FileComplaintScreen(),
      infoDisplay: (context) => const InfoDisplayScreen(),
      otherMatesLink: (context) => const OtherMatesLinkScreen(),
      expenseDivision: (context) => const ExpenseDivisionScreen(),
      roomNotices: (context) => const RoomNoticesScreen(),
      residentInfo: (context) => const ResidentInfoScreen(),
      uploadNotices: (context) => const UploadNoticesScreen(),
      checkComplaints: (context) => const CheckComplaintsScreen(),
      messUpdatation: (context) => const MessUpdatationScreen(),
      noticeDetail: (context) => const NoticeDetailScreen(),
      residentDetail: (context) => const ResidentDetailScreen(),
      complaintDetail: (context) => const ComplaintDetailScreen(),
      editProfile: (context) => const EditProfileScreen(),
      changePassword: (context) => const ChangePasswordScreen(),
      createResidentAccount: (context) =>
      const CreateResidentAccountScreen(),
      createAdminAccount: (context) =>
      const CreateAdminAccountScreen(),
      residentSettings: (context) => const ResidentSettingsScreen(),
      adminSettings: (context) => const AdminSettingsScreen(),
      manageResidents: (context) => const ManageResidentsScreen(),
      manageAdmins: (context) => const ManageAdminsScreen(),
      pastResidents: (context) => const PastResidentsScreen(),
      AppRoutes.adminNotices: (context) => const AdminNoticesScreen(),
      AppRoutes.residentComplaints: (context) => const ResidentComplaintsScreen(),
      AppRoutes.editAdmin: (context) {
        final adminId = ModalRoute.of(context)!.settings.arguments as String;
        return EditAdminScreen(adminUserId: adminId);
      },
    };
  }
}
