import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shineart_user/common/widgets/custom_app_bar_widget.dart';
import 'package:shineart_user/common/widgets/footer_web_widget.dart';
import 'package:shineart_user/common/enums/footer_type_enum.dart';
import 'package:shineart_user/features/about_us/models/about_us_model.dart';
import 'package:shineart_user/features/about_us/providers/about_us_provider.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/routes.dart';
import 'package:shineart_user/utill/styles.dart';
import 'package:shineart_user/utill/dimensions.dart';

class AboutUsScreenV3 extends StatefulWidget {
  const AboutUsScreenV3({super.key});

  @override
  State<AboutUsScreenV3> createState() => _AboutUsScreenV3State();
}

class _AboutUsScreenV3State extends State<AboutUsScreenV3> {
  @override
  void initState() {
  super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('about_us', context)),
      body: Consumer<AboutUsProvider>(
        builder: (context, aboutUsProvider, child) {
          if (aboutUsProvider.aboutUsModel == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final aboutUsData = aboutUsProvider.aboutUsModel!;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Center(
                  child: SizedBox(
                    width: Dimensions.webScreenWidth,
                    child: Column(
                      children: [
                        const SizedBox(height: 80),
                        _buildHeroSection(context, aboutUsData.heroSection),
                        const SizedBox(height: 100),
                        _buildShineArtSection(context, aboutUsData.shineArtSection),
                        const SizedBox(height: 100),
                        _buildWhyChooseUsSection(context, aboutUsData.whyChooseUsSection),
                        const SizedBox(height: 100),
                        _buildStatsSection(context, aboutUsData.statsSection),
                        const SizedBox(height: 100),
                        _buildMissionVisionSection(context, aboutUsData.missionVisionSection),
                        const SizedBox(height: 100),
                        _buildTeamSection(context, aboutUsData.teamSection),
                        const SizedBox(height: 100),
                        _buildCTASection(context, aboutUsData.ctaSection),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ),
              const FooterWebWidget(footerType: FooterType.sliver),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context, HeroSection heroSection) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isMobile = constraints.maxWidth < 800;
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 30 : 60),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).primaryColor.withOpacity(0.1),
                Theme.of(context).primaryColor.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(Dimensions.radiusSizeLarge),
          ),
          child: Column(
            children: [
              Text(
                heroSection.title,
                textAlign: TextAlign.center,
                style: rubikBold.copyWith(
                  fontSize: isMobile ? 32 : 48,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                heroSection.subtitle,
                textAlign: TextAlign.center,
                style: rubikRegular.copyWith(
                  fontSize: isMobile ? Dimensions.fontSizeDefault : Dimensions.fontSizeLarge,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () {
                  // navigate to home screen
                  Navigator.of(context).pushReplacementNamed(RouteHelper.getDashboardRoute(context, '0', action: RouteAction.pushNamedAndRemoveUntil));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 20 : 40,
                    vertical: isMobile ? 10 : 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Dimensions.radiusSizeLarge),
                  ),
                  elevation: 10,
                ),
                child: Text(
                  heroSection.buttonText,
                  style: rubikBold.copyWith(
                    fontSize: isMobile ? Dimensions.fontSizeDefault : Dimensions.fontSizeLarge,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShineArtSection(BuildContext context, ShineArtSection shineArtSection) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 30),
      child: Column(
        children: [
          Text(
            shineArtSection.title,
            style: rubikBold.copyWith(
              fontSize: Dimensions.fontSizeOverLarge,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            shineArtSection.description,
            textAlign: TextAlign.center,
            style: rubikRegular.copyWith(
              fontSize: Dimensions.fontSizeLarge,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 40),
          LayoutBuilder(
            builder: (context, constraints) {
                int i = 0;

              if (constraints.maxWidth < 800) {
                // Mobile layout - stack vertically
                return Column(
                  children: shineArtSection.features.map((feature) {
                    i++;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 30),
                      child: _buildFeatureCard(
                        context,
                        icon: _getIconForFeature(i),
                        title: feature.title,
                        description: feature.description,
                      ),
                    );
                  }).toList(),
                );
              } else {
                // Desktop layout - horizontal row
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: shineArtSection.features.map((feature) {
                    i++;
                    return _buildFeatureCard(
                      context,
                      icon: _getIconForFeature(i),
                      title: feature.title,
                      description: feature.description,
                    );
                  }).toList(),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  IconData _getIconForFeature(int title) {
    switch (title) {
      case 1:
        return Icons.palette_outlined;
      case 2:
        return Icons.groups_outlined;
      case 3:
        return Icons.auto_awesome_outlined;
      default:
        return Icons.help_outline;
    }
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: 300,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusSizeLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 50,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: rubikBold.copyWith(fontSize: Dimensions.fontSizeLarge),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: rubikRegular.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildWhyChooseUsSection(BuildContext context, WhyChooseUsSection whyChooseUsSection) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 30),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.05),
      ),
      child: Column(
        children: [
          Text(
            whyChooseUsSection.title,
            style: rubikBold.copyWith(
              fontSize: Dimensions.fontSizeOverLarge,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            whyChooseUsSection.description,
            textAlign: TextAlign.center,
            style: rubikRegular.copyWith(
              fontSize: Dimensions.fontSizeLarge,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 50),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 800) {
                // Mobile layout - stack vertically
                return Column(
                  children: whyChooseUsSection.items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 30),
                      child: _buildWhyCard(
                        context,
                        number: item.number,
                        title: item.title,
                        description: item.description,
                      ),
                    );
                  }).toList(),
                );
              } else {
                // Desktop layout - horizontal row
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: whyChooseUsSection.items.map((item) {
                    return _buildWhyCard(
                      context,
                      number: item.number,
                      title: item.title,
                      description: item.description,
                    );
                  }).toList(),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWhyCard(
    BuildContext context, {
    required String number,
    required String title,
    required String description,
  }) {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusSizeLarge),
        border: Border.all(
          color: Theme.of(context).primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(Dimensions.radiusSizeFifty),
            ),
            child: Center(
              child: Text(
                number,
                style: rubikBold.copyWith(
                  fontSize: 24,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: rubikBold.copyWith(fontSize: Dimensions.fontSizeLarge),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: rubikRegular.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context, StatsSection statsSection) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Text(
            statsSection.title,
            style: rubikBold.copyWith(
              fontSize: Dimensions.fontSizeOverLarge,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            statsSection.description,
            textAlign: TextAlign.center,
            style: rubikRegular.copyWith(
              fontSize: Dimensions.fontSizeLarge,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 50),
          LayoutBuilder(
            builder: (context, constraints) {
              int i = 0;
              if (constraints.maxWidth < 800) {
                // Mobile layout - stack vertically with 2 columns
                return Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: statsSection.stats.map((stat) {
                i++;

                    return _buildStatCard(
                      context,
                      count: stat.count,
                      label: stat.label,
                      icon: _getIconForStat(i),
                    );
                  }).toList(),
                );
              } else {
                
                // Desktop layout - horizontal row
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: statsSection.stats.map((stat) {
                i++;

                    return _buildStatCard(
                      context,
                      count: stat.count,
                      label: stat.label,
                      icon: _getIconForStat(i),
                    );
                  }).toList(),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  IconData _getIconForStat(int label) {
    switch (label) {
      case 1:
        return Icons.auto_graph_outlined;
      case 2:
        return Icons.people_outline;
      case 3:
        return Icons.palette_outlined;
      case 4:
        return Icons.brush_outlined;
      default:
        return Icons.help_outline;
    }
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String count,
    required String label,
    required IconData icon,
  }) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusSizeLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 40,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(height: 20),
          Text(
            count,
            style: rubikBold.copyWith(
              fontSize: 36,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: rubikRegular.copyWith(
              fontSize: Dimensions.fontSizeDefault,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMissionVisionSection(BuildContext context, MissionVisionSection missionVisionSection) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 30),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 800) {
                // Mobile layout - stack vertically
                return Column(
                  children: [
                    _buildMissionVisionCard(
                      context,
                      title: missionVisionSection.mission.title,
                      description: missionVisionSection.mission.description,
                      icon: Icons.rocket_launch_outlined,
                      isPrimary: true,
                    ),
                    const SizedBox(height: 30),
                    _buildMissionVisionCard(
                      context,
                      title: missionVisionSection.vision.title,
                      description: missionVisionSection.vision.description,
                      icon: Icons.visibility_outlined,
                      isPrimary: false,
                    ),
                  ],
                );
              } else {
                // Desktop layout - horizontal row
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildMissionVisionCard(
                      context,
                      title: missionVisionSection.mission.title,
                      description: missionVisionSection.mission.description,
                      icon: Icons.rocket_launch_outlined,
                      isPrimary: true,
                    ),
                    _buildMissionVisionCard(
                      context,
                      title: missionVisionSection.vision.title,
                      description: missionVisionSection.vision.description,
                      icon: Icons.visibility_outlined,
                      isPrimary: false,
                    ),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMissionVisionCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required bool isPrimary,
  }) {
    return Container(
      width: 500,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: isPrimary
            ? Theme.of(context).primaryColor.withOpacity(0.1)
            : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusSizeLarge),
        border: Border.all(
          color: isPrimary
              ? Theme.of(context).primaryColor.withOpacity(0.3)
              : Colors.grey.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: isPrimary
                  ? Theme.of(context).primaryColor
                  : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(Dimensions.radiusSizeFifty),
            ),
            child: Center(
              child: Icon(
                icon,
                size: 35,
                color: isPrimary ? Colors.white : Theme.of(context).primaryColor,
              ),
            ),
          ),
          const SizedBox(height: 30),
          Text(
            title,
            style: rubikBold.copyWith(
              fontSize: Dimensions.fontSizeLarge,
              color: isPrimary ? Theme.of(context).primaryColor : null,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            description,
            style: rubikRegular.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamSection(BuildContext context, TeamSection teamSection) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Text(
            getTranslated('company_profile_title', context),
            style: rubikBold.copyWith(
              fontSize: Dimensions.fontSizeOverLarge,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            getTranslated('company_profile_description', context),
            textAlign: TextAlign.center,
            style: rubikRegular.copyWith(
              fontSize: Dimensions.fontSizeLarge,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 50),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 800) {
                // Mobile layout - center the button
                return Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      const url = 'https://admin.shineart.com.sa/public/storage/shineart.pdf';
                      if (await canLaunchUrl(Uri.parse(url))) {
                        await launchUrl(Uri.parse(url));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Could not open the PDF file'),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 20,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Dimensions.radiusSizeLarge),
                      ),
                      elevation: 10,
                    ),
                    child: Text(
                      getTranslated('download_profile', context),
                      style: rubikBold.copyWith(
                        fontSize: Dimensions.fontSizeLarge,
                      ),
                    ),
                  ),
                );
              } else {
                // Desktop layout - center the button
                return Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      const url = 'https://admin.shineart.com.sa/public/storage/shineart.pdf';
                      if (await canLaunchUrl(Uri.parse(url))) {
                        await launchUrl(Uri.parse(url));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Could not open the PDF file'),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 20,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Dimensions.radiusSizeLarge),
                      ),
                      elevation: 10,
                    ),
                    child: Text(
                      getTranslated('download_profile', context),
                      style: rubikBold.copyWith(
                        fontSize: Dimensions.fontSizeLarge,
                      ),
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCTASection(BuildContext context, CtaSection ctaSection) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(80),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(Dimensions.radiusSizeLarge),
      ),
      child: Column(
        children: [
          Text(
            ctaSection.title,
            textAlign: TextAlign.center,
            style: rubikBold.copyWith(
              fontSize: 36,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            ctaSection.description,
            textAlign: TextAlign.center,
            style: rubikRegular.copyWith(
              fontSize: Dimensions.fontSizeLarge,
              color: Colors.white.withOpacity(0.9),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 40),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 800) {
                // Mobile layout - stack vertically
                return Column(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        // TODO: Implement artist signup
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Theme.of(context).primaryColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimensions.radiusSizeLarge),
                        ),
                        minimumSize: const Size(200, 50),
                      ),
                      child: Text(
                        ctaSection.button1Text,
                        style: rubikBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                      ),
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton(
                      onPressed: () {
                        // TODO: Implement browse art
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white, width: 2),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimensions.radiusSizeLarge),
                        ),
                        minimumSize: const Size(200, 50),
                      ),
                      child: Text(
                        ctaSection.button2Text,
                        style: rubikBold.copyWith(
                          fontSize: Dimensions.fontSizeLarge,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                );
              } else {
                // Desktop layout - horizontal row
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        // TODO: Implement artist signup
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Theme.of(context).primaryColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimensions.radiusSizeLarge),
                        ),
                      ),
                      child: Text(
                        ctaSection.button1Text,
                        style: rubikBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                      ),
                    ),
                    const SizedBox(width: 20),
                    OutlinedButton(
                      onPressed: () {
                        // TODO: Implement browse art
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white, width: 2),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimensions.radiusSizeLarge),
                        ),
                      ),
                      child: Text(
                        ctaSection.button2Text,
                        style: rubikBold.copyWith(
                          fontSize: Dimensions.fontSizeLarge,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
