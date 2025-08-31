import 'package:flutter/material.dart';
import 'package:shineart_user/common/enums/footer_type_enum.dart';
import 'package:shineart_user/common/widgets/custom_app_bar_widget.dart';
import 'package:shineart_user/common/widgets/footer_web_widget.dart';
import 'package:shineart_user/localization/language_constrants.dart';

// --- كلاسات مساعدة موجودة عندك (نسخة مبسطة) ---

class Dimensions {
  static const double paddingSizeDefault = 16.0;
  static const double webScreenWidth = 1170.0;
  static const double fontSizeExtraLarge = 28.0;
  static const double fontSizeLarge = 22.0;
  static const double fontSizeDefault = 16.0;
}

class ResponsiveHelper2 {
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1100;
  }

  static bool isTab(BuildContext context) {
    return MediaQuery.of(context).size.width >= 800 &&
        MediaQuery.of(context).size.width < 1100;
  }

  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 800;
  }
}

// --- بداية صفحة "من نحن" ---

class VidyardAboutUsScreen extends StatelessWidget {
  const VidyardAboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // الألوان المستخدمة في الصفحة للمحاكاة
    const Color sectionBackgroundColor = Color(0xFFF7F9FA);
    const Color ctaBackgroundColor = Color(0xFFE3F2FD); // لون أزرق فاتح للـ CTA

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('about_us', context)),
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Center(
            child: SizedBox(
              width: Dimensions.webScreenWidth,
              child: Column(
                children: [
                  const SizedBox(height: 80),
                  const _HeroSection(),
                  const SizedBox(height: 100),
                  _StorySection(
                    title: 'Our Story',
                    text:
                        'Founded in a small dorm room, our mission has always been to simplify video for everyone. We believe in the power of visual communication to connect people and ideas in a more human way. From our humble beginnings, we\'ve grown into a platform trusted by millions worldwide.',
                    // رح نستخدم Placeholder كبديل للصورة
                    image: Container(
                        color: Colors.grey[300], width: 400, height: 300),
                    imageOnLeft: false,
                  ),
                  const SizedBox(height: 100),
                  Container(
                    width: double.infinity,
                    color: sectionBackgroundColor,
                    padding: const EdgeInsets.symmetric(vertical: 80),
                    child: const Center(
                      child: SizedBox(
                        width: Dimensions.webScreenWidth,
                        child: _ValuesSection(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 100),
                  const _LeadershipSection(),
                  const SizedBox(height: 100),
                  Container(
                    width: double.infinity,
                    color: ctaBackgroundColor,
                    padding: const EdgeInsets.symmetric(
                        vertical: 80,
                        horizontal: Dimensions.paddingSizeDefault),
                    child: const Center(
                      child: SizedBox(
                        width: Dimensions.webScreenWidth,
                        child: _JoinUsSection(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const FooterWebWidget(footerType: FooterType.sliver),

      ]),
    );
  }
}

// --- قسم Hero الرئيسي ---

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
      child: Column(
        children: [
          SelectableText(
            'We’re on a mission to make the world a more creative and connected place.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: ResponsiveHelper2.isDesktop(context) ? 48 : 32,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 24),
          SelectableText(
            'Our platform helps businesses transform communications and drive more revenue through the strategic use of online video. We are the key to unlocking your potential.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: ResponsiveHelper2.isDesktop(context) ? 20 : 16,
              color: Colors.black54,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// --- قسم القصة (نص مع صورة) ---

class _StorySection extends StatelessWidget {
  final String title;
  final String text;
  final Widget image;
  final bool imageOnLeft;

  const _StorySection({
    required this.title,
    required this.text,
    required this.image,
    this.imageOnLeft = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMobile = ResponsiveHelper2.isMobile(context);

    final textWidget = Column(
      crossAxisAlignment:
          isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        Text(
          text,
          textAlign: isMobile ? TextAlign.center : TextAlign.start,
          style:
              const TextStyle(fontSize: 18, color: Colors.black54, height: 1.6),
        ),
      ],
    );

    final imageWidget = Padding(
      padding: const EdgeInsets.all(16.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: image,
      ),
    );

    List<Widget> children = [
      Expanded(flex: 2, child: textWidget),
      const SizedBox(width: 40, height: 40),
      Expanded(flex: 3, child: imageWidget),
    ];

    if (imageOnLeft) {
      children = children.reversed.toList();
    }

    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
      child: isMobile
          ? Column(children: [imageWidget, ...children.whereType<Expanded>()])
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: children,
            ),
    );
  }
}

// --- قسم القيم (شبكة) ---

class _ValuesSection extends StatelessWidget {
  const _ValuesSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
      child: Column(
        children: [
          const Text(
            'Our Values',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 40),
          GridView.count(
            crossAxisCount: ResponsiveHelper2.isDesktop(context)
                ? 3
                : (ResponsiveHelper2.isTab(context) ? 2 : 1),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 30,
            mainAxisSpacing: 30,
            childAspectRatio: ResponsiveHelper2.isMobile(context) ? 2.5 : 1.8,
            children: const [
              _ValueCard(
                icon: Icons.favorite_border,
                title: 'User-Obsessed',
                description:
                    'We are deeply committed to our users\' success and happiness.',
              ),
              _ValueCard(
                icon: Icons.group_work_outlined,
                title: 'One Team',
                description:
                    'We win and lose together, supporting each other along the way.',
              ),
              _ValueCard(
                icon: Icons.lightbulb_outline,
                title: 'Innovation',
                description:
                    'We constantly push boundaries and are not afraid to fail.',
              ),
              _ValueCard(
                icon: Icons.verified_user_outlined,
                title: 'Authenticity',
                description:
                    'We are genuine, transparent, and operate with integrity.',
              ),
              _ValueCard(
                icon: Icons.handshake_outlined,
                title: 'Collaboration',
                description:
                    'We believe the best ideas come from working together.',
              ),
              _ValueCard(
                icon: Icons.emoji_events_outlined,
                title: 'Excellence',
                description:
                    'We strive for the highest quality in everything we do.',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ValueCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _ValueCard(
      {required this.icon, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.blue, size: 36),
        const SizedBox(height: 16),
        Text(title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(
          description,
          style:
              const TextStyle(fontSize: 16, color: Colors.black54, height: 1.5),
        ),
      ],
    );
  }
}

// --- قسم الإدارة (مؤقتاً عنوان فقط) ---
class _LeadershipSection extends StatelessWidget {
  const _LeadershipSection();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Text(
          'Our Leadership',
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20),
        Text(
          'Our leaders are dedicated to fostering a culture of innovation and growth.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.black54, height: 1.6),
        ),
        SizedBox(height: 40),
        // يمكنك هنا إضافة GridView مشابه لقسم القيم لعرض صور وأسماء القادة
        Wrap(
          spacing: 20,
          runSpacing: 20,
          alignment: WrapAlignment.center,
          children: [
            _ProfileCard(name: 'Michael Litt', title: 'Co-Founder & CEO'),
            _ProfileCard(name: 'Devon Galloway', title: 'Co-Founder & CTO'),
            _ProfileCard(name: 'Steve Johnson', title: 'President & CRO'),
            _ProfileCard(name: 'Jane Doe', title: 'Chief Marketing Officer'),
          ],
        )
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final String name;
  final String title;
  const _ProfileCard({required this.name, required this.title});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Column(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: Colors.grey[200],
            child: Icon(Icons.person, size: 50, color: Colors.grey[400]),
          ),
          const SizedBox(height: 16),
          Text(name,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// --- قسم انضم إلينا (CTA) ---

class _JoinUsSection extends StatelessWidget {
  const _JoinUsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Come Join Us!',
          style: TextStyle(
              fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 16),
        const Text(
          'We\'re always looking for talented people to join our team. \nHelp us shape the future of communication.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.black54, height: 1.5),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
            textStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          child: const Text('View Open Roles'),
        ),
      ],
    );
  }
}
