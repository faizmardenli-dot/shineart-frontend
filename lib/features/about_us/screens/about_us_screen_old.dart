import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shineart_user/common/widgets/custom_app_bar_widget.dart';
import 'package:shineart_user/common/widgets/footer_web_widget.dart';
import 'package:shineart_user/common/enums/footer_type_enum.dart';
import 'package:shineart_user/utill/styles.dart';

class AboutUsScreen2 extends StatelessWidget {
  const AboutUsScreen2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: 'About Us'),
      body: Center(
        child: SizedBox(
          width: 1170,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildHeroSection(context),
                _buildStatsSection(context),
                _buildHistorySection(context),
                _buildClientsSection(context),
                _buildContactFormSection(context),
                const FooterWebWidget(footerType: FooterType.nonSliver),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40.0),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey[100],
      ),
      child: Column(
        children: [
          Text(
            'Best Managed Printing Services Company in Saudi Arabia',
            textAlign: TextAlign.center,
            style: rubikBold.copyWith(fontSize: 32),
          ),
          const SizedBox(height: 20),
          Text(
            'Managed print services (MPS) are services offered by Ezorder to optimize or manage a company’s printing output. You will be able to track how the printer, fax, copier and MFP fleet is being used, the problems, and the user’s satisfaction.',
            textAlign: TextAlign.center,
            style: rubikRegular.copyWith(fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
            ),
            child: const Text('Ask for Quotation / Request a Call'),
          ),
          const SizedBox(height: 40),
          CachedNetworkImage(
            imageUrl: 'https://placehold.co/800x400.png?text=Printer+Services',
            placeholder: (context, url) => const CircularProgressIndicator(),
            errorWidget: (context, url, error) => const Icon(Icons.error),
            width: MediaQuery.of(context).size.width * 0.7,
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context) {
    bool isScreenWide = MediaQuery.of(context).size.width >= 800;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 50.0, horizontal: 20.0),
      color: Colors.white,
      child: isScreenWide
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn('6+', 'Years of Experience'),
                _buildStatColumn('10,000+', 'Devices as Machines in Field'),
                _buildStatColumn('24/7', 'Availability all over Saudi Arabia'),
                _buildStatColumn('35+', 'Certified Engineers'),
              ],
            )
          : Column(
              children: [
                _buildStatColumn('6+', 'Years of Experience'),
                const SizedBox(height: 30),
                _buildStatColumn('10,000+', 'Devices as Machines in Field'),
                const SizedBox(height: 30),
                _buildStatColumn('24/7', 'Availability all over Saudi Arabia'),
                const SizedBox(height: 30),
                _buildStatColumn('35+', 'Certified Engineers'),
              ],
            ),
    );
  }

  Widget _buildStatColumn(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: rubikBold.copyWith(fontSize: 36, color: Colors.blueAccent),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: rubikRegular.copyWith(fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildHistorySection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40.0),
      width: double.infinity,
      child: Column(
        children: [
          Text(
            'Why Choose MPS With Us?',
            style: rubikBold.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 20),
          Text(
            'Our wealth of experience means you can count on us. We know what we’re doing, and with us, you’ll get all the benefits in the field. EZ Order’s extensive MPS printing services reach across Saudi Arabia, so we’re always there when you need us. And what truly distinguishes us is our certified team, a group that is dedicated to delivering you the best MPS services. When you choose us for managed printing solutions (MPS), you are selecting a partner with experience, reliability, and excellence. And if you need more than our word, let the numbers do the talking.',
            textAlign: TextAlign.center,
            style: rubikRegular.copyWith(fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 40),
          _buildHistoryTimeline(context),
        ],
      ),
    );
  }

  Widget _buildHistoryTimeline(BuildContext context) {
    // A simplified timeline. A more complex implementation could use a package.
    return Column(
      children: [
        _buildTimelineTile(
          context: context,
          year: 'Step 1',
          title: 'Initial Consultation',
          description: 'We start by understanding your current printing environment, challenges, and goals.',
          imageUrl: 'https://placehold.co/300x200.png?text=Consultation',
        ),
        _buildTimelineTile(
          context: context,
          year: 'Step 2',
          title: 'Customized Solution Design',
          description: 'Based on our assessment, we design a tailored MPS solution that aligns with your business objectives.',
          imageUrl: 'https://placehold.co/300x200.png?text=Solution+Design',
        ),
        _buildTimelineTile(
          context: context,
          year: 'Step 3',
          title: 'Implementation and Support',
          description: 'We handle the entire implementation process and provide ongoing support to ensure a seamless transition.',
          imageUrl: 'https://placehold.co/300x200.png?text=Implementation',
        ),
      ],
    );
  }

  Widget _buildTimelineTile({required BuildContext context, required String year, required String title, required String description, required String imageUrl}) {
    bool isScreenWide = MediaQuery.of(context).size.width >= 800;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: isScreenWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: _buildTimelineContent(year, title, description),
                ),
                const SizedBox(width: 40),
                Expanded(
                  flex: 3,
                  child: _buildTimelineImage(imageUrl),
                ),
              ],
            )
          : Column(
              children: [
                _buildTimelineContent(year, title, description),
                const SizedBox(height: 20),
                _buildTimelineImage(imageUrl),
              ],
            ),
    );
  }

  Widget _buildTimelineContent(String year, String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(year, style: rubikBold.copyWith(fontSize: 24, color: Colors.blueAccent)),
        const SizedBox(height: 10),
        Text(title, style: rubikBold.copyWith(fontSize: 20)),
        const SizedBox(height: 10),
        Text(description, style: rubikRegular.copyWith(fontSize: 16, height: 1.5)),
      ],
    );
  }

  Widget _buildTimelineImage(String imageUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12.0),
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
        errorWidget: (context, url, error) => const Icon(Icons.error),
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildClientsSection(BuildContext context) {
    bool isScreenWide = MediaQuery.of(context).size.width >= 800;
    // Placeholder for a team section
    return Container(
      padding: const EdgeInsets.all(40.0),
      color: Colors.grey[100],
      child: Column(
        children: [
          Text(
            'Few Of Our Clients',
            style: rubikBold.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 20),
          Text(
            'We are proud to have worked with a diverse range of clients across various industries.',
            textAlign: TextAlign.center,
            style: rubikRegular.copyWith(fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 40),
          isScreenWide
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildClientLogo('https://placehold.co/150x80.png?text=Client+1'),
                    _buildClientLogo('https://placehold.co/150x80.png?text=Client+2'),
                    _buildClientLogo('https://placehold.co/150x80.png?text=Client+3'),
                    _buildClientLogo('https://placehold.co/150x80.png?text=Client+4'),
                  ],
                )
              : Column(
                  children: [
                    _buildClientLogo('https://placehold.co/150x80.png?text=Client+1'),
                    const SizedBox(height: 20),
                    _buildClientLogo('https://placehold.co/150x80.png?text=Client+2'),
                    const SizedBox(height: 20),
                    _buildClientLogo('https://placehold.co/150x80.png?text=Client+3'),
                    const SizedBox(height: 20),
                    _buildClientLogo('https://placehold.co/150x80.png?text=Client+4'),
                  ],
                )
        ],
      ),
    );
  }

  Widget _buildClientLogo(String imageUrl) {
    return ClientLogo(imageUrl: imageUrl);
  }

  Widget _buildContactFormSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40.0),
      width: double.infinity,
      child: Column(
        children: [
          Text(
            'Request Call / Registration',
            style: rubikBold.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 40),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Directionality(
                  textDirection: Localizations.localeOf(context).languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                  child: TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                ),
                const SizedBox(height: 20),
                Directionality(
                  textDirection: Localizations.localeOf(context).languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                  child: TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                ),
                ),
                const SizedBox(height: 20),
                Directionality(
                  textDirection: Localizations.localeOf(context).languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                  child: TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                    border: OutlineInputBorder(),
                  ),
                ),
                ),
                const SizedBox(height: 20),
                Directionality(
                  textDirection: Localizations.localeOf(context).languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                  child: TextFormField(
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Message',
                    border: OutlineInputBorder(),
                  ),
                ),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                  ),
                  child: const Text('Submit'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ClientLogo extends StatefulWidget {
  final String imageUrl;

  const ClientLogo({super.key, required this.imageUrl});

  @override
  // ignore: library_private_types_in_public_api
  _ClientLogoState createState() => _ClientLogoState();
}

class _ClientLogoState extends State<ClientLogo> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final scale = _isHovered ? 1.1 : 1.0;
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(scale),
        transformAlignment: Alignment.center,
        child: CachedNetworkImage(
          imageUrl: widget.imageUrl,
          width: 150,
          placeholder: (context, url) => const CircularProgressIndicator(),
          errorWidget: (context, url, error) => const Icon(Icons.error),
        ),
      ),
    );
  }
}
