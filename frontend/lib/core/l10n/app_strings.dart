import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings/settings_provider.dart';

class AppStrings {
  const AppStrings(this.localeCode);

  final String localeCode;

  bool get isArabic => localeCode == 'ar';

  static AppStrings of(BuildContext context) {
    try {
      final settings = context.watch<SettingsProvider>();
      return AppStrings(settings.localeCode);
    } catch (_) {
      return const AppStrings('en');
    }
  }

  String get appTitle => 'Nexus AI';
  String get welcomeSubtitle => isArabic
      ? 'مساعدك الذكي الذي يحترم خصوصيتك'
      : 'Your privacy-respecting AI assistant';
  String get startConversationHint =>
      isArabic ? 'ابدأ محادثة أدناه' : 'Start a conversation below';
  String get newConversation => isArabic ? 'محادثة جديدة' : 'New Conversation';
  String get noConversationsYet =>
      isArabic ? 'لا توجد محادثات بعد' : 'No conversations yet';
  String get startNewToBegin =>
      isArabic ? 'ابدأ محادثة جديدة للبدء' : 'Start a new conversation to begin';
  String get toggleTheme => isArabic ? 'تبديل المظهر' : 'Toggle theme';
  String get settings => isArabic ? 'الإعدادات' : 'Settings';
  String get messageHint =>
      isArabic ? 'راسل Nexus AI...' : 'Message Nexus AI...';
  String get stopGenerating =>
      isArabic ? 'إيقاف التوليد' : 'Stop generating';
  String get images => isArabic ? 'صور' : 'Images';
  String get videos => isArabic ? 'فيديوهات' : 'Videos';
  String get files => isArabic ? 'ملفات' : 'Files';
  String get liveVoice => isArabic ? 'محادثة صوتية مباشرة' : 'Live voice';
  String get dictate => isArabic ? 'إملاء صوتي' : 'Dictate';
  String get rename => isArabic ? 'إعادة تسمية' : 'Rename';
  String get delete => isArabic ? 'حذف' : 'Delete';
  String get renameConversation =>
      isArabic ? 'إعادة تسمية المحادثة' : 'Rename conversation';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get save => isArabic ? 'حفظ' : 'Save';
  String get copy => isArabic ? 'نسخ' : 'Copy';
  String get resend => isArabic ? 'إعادة إرسال' : 'Resend';
  String get editAndResend =>
      isArabic ? 'تعديل وإعادة إرسال' : 'Edit & Resend';
  String get editMessage => isArabic ? 'تعديل الرسالة' : 'Edit message';
  String get copyCode => isArabic ? 'نسخ الكود' : 'Copy code';
  String get readAloud => isArabic ? 'قراءة بصوت عالٍ' : 'Read aloud';
  String get copiedToClipboard =>
      isArabic ? 'تم النسخ إلى الحافظة' : 'Copied to clipboard';
  String get ttsNotAvailable => isArabic
      ? 'تحويل النص إلى كلام غير متاح'
      : 'Text-to-speech not available';
  String get edited => isArabic ? '(معدّلة)' : '(edited)';
  String get sourcesPrefix => isArabic ? 'المصادر:' : 'Sources:';

  String messageCountLabel(int count) {
    if (isArabic) {
      return '$count رسائل';
    }
    return '$count ${count == 1 ? 'message' : 'messages'}';
  }

  // Settings strings
  String get backendUrl => isArabic ? 'رابط الخادم' : 'Backend URL';
  String get testConnection =>
      isArabic ? 'اختبار الاتصال' : 'Test Connection';
  String get connected => isArabic ? 'متصل' : 'Connected';
  String get connectionFailed =>
      isArabic ? 'فشل الاتصال' : 'Connection failed';
  String get aiProvider => isArabic ? 'مزود الذكاء الاصطناعي' : 'AI Provider';
  String get model => isArabic ? 'النموذج' : 'Model';
  String get defaultModelOption =>
      isArabic ? 'الافتراضي (من الخادم)' : 'Server Default';
  String get refreshModels => isArabic ? 'تحديث النماذج' : 'Refresh Models';
  String get streamingResponses =>
      isArabic ? 'البث المباشر للردود' : 'Stream Responses';
  String get themeMode => isArabic ? 'المظهر' : 'Theme';
  String get themeSystem => isArabic ? 'النظام' : 'System';
  String get themeLight => isArabic ? 'فاتح' : 'Light';
  String get themeDark => isArabic ? 'داكن' : 'Dark';
  String get language => isArabic ? 'اللغة' : 'Language';
  String get resetDefaults =>
      isArabic ? 'استعادة الافتراضي' : 'Reset to Defaults';
}
