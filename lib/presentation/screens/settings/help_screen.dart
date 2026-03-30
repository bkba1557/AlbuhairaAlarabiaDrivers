// lib/presentation/screens/settings/help_screen.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';


class HelpScreen extends StatelessWidget {
  const HelpScreen({Key? key}) : super(key: key);
  
  BuildContext get context => context;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مركز المساعدة'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // البطاقة الرئيسية
            _buildHelpCard(),
            const SizedBox(height: 24),

            // الأسئلة الشائعة
            _buildFaqSection(),
            const SizedBox(height: 24),

            // قنوات الدعم
            _buildSupportChannels(),
            const SizedBox(height: 24),

            // معلومات الاتصال
            _buildContactInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.help_outline,
              size: 64,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),
            const Text(
              'كيف يمكننا مساعدتك؟',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'نحن هنا لمساعدتك في أي استفسار أو مشكلة تواجهك',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqSection() {
    final List<FaqItem> faqItems = [
      FaqItem(
        question: 'كيف أقوم بقبول طلب جديد؟',
        answer: 'اذهب إلى قسم "الطلبات المتاحة" ثم اضغط على زر "قبول الطلب" بجانب أي طلب متاح.',
      ),
      FaqItem(
        question: 'كيف أتتبع موقع العميل؟',
        answer: 'استخدم خريطة التتبع في شاشة تفاصيل الطلب لمشاهدة موقع العميل وأفضل الطرق للوصول إليه.',
      ),
      FaqItem(
        question: 'ماذا أفعل إذا لم أستطع الاتصال بالعميل؟',
        answer: 'يمكنك استخدام نظام الدردشة داخل التطبيق أو الاتصال بالدعم الفني للمساعدة.',
      ),
      FaqItem(
        question: 'كيف أؤكد تسليم الطلب؟',
        answer: 'بعد تسليم الطلب، اذهب إلى شاشة "إثبات التسليم" وقم برفع صور الإثبات وإدخال كود التسليم.',
      ),
      FaqItem(
        question: 'كيف أتحقق من أرباحي؟',
        answer: 'اذهب إلى قسم "الأرباح" لمشاهدة إحصائياتك التفصيلية والأرباح اليومية والأسبوعية.',
      ),
      FaqItem(
        question: 'ماذا أفعل إذا واجهت مشكلة فنية؟',
        answer: 'اتصل بالدعم الفني على الرقم 920000000 أو عبر البريد الإلكتروني support@delivery.com',
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الأسئلة الشائعة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...faqItems.map((faq) => _buildFaqItem(faq)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqItem(FaqItem faq) {
    return ExpansionTile(
      title: Text(
        faq.question,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Text(
            faq.answer,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSupportChannels() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'قنوات الدعم',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // الدردشة المباشرة
            _buildSupportOption(
              icon: Icons.chat,
              title: 'الدردشة المباشرة',
              subtitle: 'تواصل مع فريق الدعم فوراً',
              onTap: () => _openChatSupport(),
              color: Colors.green,
            ),
            const SizedBox(height: 12),
            
            // الاتصال الهاتفي
            _buildSupportOption(
              icon: Icons.phone,
              title: 'الاتصال الهاتفي',
              subtitle: 'اتصل بنا على 920000000',
              onTap: () => _makePhoneCall(),
              color: Colors.blue,
            ),
            const SizedBox(height: 12),
            
            // البريد الإلكتروني
            _buildSupportOption(
              icon: Icons.email,
              title: 'البريد الإلكتروني',
              subtitle: 'أرسل استفسارك إلى support@delivery.com',
              onTap: () => _sendEmail(),
              color: Colors.orange,
            ),
            const SizedBox(height: 12),
            
            // التقارير الفنية
            _buildSupportOption(
              icon: Icons.bug_report,
              title: 'الإبلاغ عن مشكلة',
              subtitle: 'أبلغ عن أي مشكلة فنية تواجهك',
              onTap: () => _reportProblem(),
              color: Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Colors.grey),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildContactInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'معلومات الاتصال',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildContactItem(
              icon: Icons.phone,
              text: '920000000',
              onTap: () => _makePhoneCall(),
            ),
            _buildContactItem(
              icon: Icons.email,
              text: 'support@delivery.com',
              onTap: () => _sendEmail(),
            ),
            _buildContactItem(
              icon: Icons.language,
              text: 'www.delivery.com',
              onTap: () => _visitWebsite(),
            ),
            _buildContactItem(
              icon: Icons.location_on,
              text: 'المملكة العربية السعودية - الرياض',
              onTap: () => _openMap(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: Colors.blue, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  // دوال التنفيذ
  void _openChatSupport() {
    // تنفيذ فتح الدردشة المباشرة
    Navigator.pushNamed(context, '/chat_support');
  }

  Future<void> _makePhoneCall() async {
    final Uri phoneUri = Uri.parse('tel:920000000');
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      _showSnackBar('تعذر فتح تطبيق الهاتف');
    }
  }

  Future<void> _sendEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'support@delivery.com',
      query: 'subject=استفسار عن تطبيق السائق&body=أهلاً بك...',
    );
    
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      _showSnackBar('تعذر فتح تطبيق البريد');
    }
  }

  void _reportProblem() {
    Navigator.pushNamed(context, '/report_problem');
  }

  Future<void> _visitWebsite() async {
    final Uri websiteUri = Uri.parse('https://www.delivery.com');
    if (await canLaunchUrl(websiteUri)) {
      await launchUrl(websiteUri);
    } else {
      _showSnackBar('تعذر فتح الموقع');
    }
  }

  void _openMap() {
    // تنفيذ فتح الخريطة
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class FaqItem {
  final String question;
  final String answer;

  FaqItem({required this.question, required this.answer});
}