import 'dart:convert';

class AboutUsModel {
  final HeroSection heroSection;
  final ShineArtSection shineArtSection;
  final WhyChooseUsSection whyChooseUsSection;
  final StatsSection statsSection;
  final MissionVisionSection missionVisionSection;
  final TeamSection teamSection;
  final CtaSection ctaSection;

  AboutUsModel({
    required this.heroSection,
    required this.shineArtSection,
    required this.whyChooseUsSection,
    required this.statsSection,
    required this.missionVisionSection,
    required this.teamSection,
    required this.ctaSection,
  });

  factory AboutUsModel.fromJson(Map<String, dynamic> json, String languageCode) {
    Map<String, dynamic> getLocalizedData(String key) {
      final value = json[key];
      Map<String, dynamic> decoded;
      if (value is String) {
        try {
          decoded = jsonDecode(value) as Map<String, dynamic>;
        } catch (_) {
          decoded = {};
        }
      } else if (value is Map) {
        decoded = Map<String, dynamic>.from(value);
      } else {
        decoded = {};
      }

      final localized = decoded[languageCode] ?? decoded['en'] ?? {};
      if (localized is Map<String, dynamic>) return localized;
      if (localized is Map) return Map<String, dynamic>.from(localized);
      return {};
    }
    return AboutUsModel(
      heroSection: HeroSection.fromJson(getLocalizedData('hero_section')),
      shineArtSection: ShineArtSection.fromJson(getLocalizedData('shine_art_section')),
      whyChooseUsSection: WhyChooseUsSection.fromJson(getLocalizedData('why_choose_us_section')),
      statsSection: StatsSection.fromJson(getLocalizedData('stats_section')),
      missionVisionSection: MissionVisionSection.fromJson(getLocalizedData('mission_vision_section')),
      teamSection: TeamSection.fromJson(getLocalizedData('team_section')),
      ctaSection: CtaSection.fromJson(getLocalizedData('cta_section')),
    );
  }
}

class HeroSection {
  final String title;
  final String subtitle;
  final String buttonText;

  HeroSection({required this.title, required this.subtitle, required this.buttonText});

  factory HeroSection.fromJson(Map<String, dynamic> json) {
    return HeroSection(
      title: json['title'],
      subtitle: json['subtitle'],
      buttonText: json['button_text'],
    );
  }
}

class ShineArtSection {
  final String title;
  final String description;
  final List<FeatureItem> features;

  ShineArtSection({required this.title, required this.description, required this.features});

  factory ShineArtSection.fromJson(Map<String, dynamic> json) {
    return ShineArtSection(
      title: json['title'],
      description: json['description'],
      features: (json['features'] as List).map((i) => FeatureItem.fromJson(i)).toList(),
    );
  }
}

class FeatureItem {
  final String title;
  final String description;

  FeatureItem({required this.title, required this.description});

  factory FeatureItem.fromJson(Map<String, dynamic> json) {
    return FeatureItem(
      title: json['title'],
      description: json['description'],
    );
  }
}

class WhyChooseUsSection {
  final String title;
  final String description;
  final List<WhyChooseUsItem> items;

  WhyChooseUsSection({required this.title, required this.description, required this.items});

  factory WhyChooseUsSection.fromJson(Map<String, dynamic> json) {
    return WhyChooseUsSection(
      title: json['title'],
      description: json['description'],
      items: (json['items'] as List).map((i) => WhyChooseUsItem.fromJson(i)).toList(),
    );
  }
}

class WhyChooseUsItem {
  final String number;
  final String title;
  final String description;

  WhyChooseUsItem({required this.number, required this.title, required this.description});

  factory WhyChooseUsItem.fromJson(Map<String, dynamic> json) {
    return WhyChooseUsItem(
      number: json['number'],
      title: json['title'],
      description: json['description'],
    );
  }
}

class StatsSection {
  final String title;
  final String description;
  final List<StatItem> stats;

  StatsSection({required this.title, required this.description, required this.stats});

  factory StatsSection.fromJson(Map<String, dynamic> json) {
    return StatsSection(
      title: json['title'],
      description: json['description'],
      stats: (json['stats'] as List).map((i) => StatItem.fromJson(i)).toList(),
    );
  }
}

class StatItem {
  final String count;
  final String label;

  StatItem({required this.count, required this.label});

  factory StatItem.fromJson(Map<String, dynamic> json) {
    return StatItem(
      count: json['count'],
      label: json['label'],
    );
  }
}

class MissionVisionSection {
  final Mission mission;
  final Vision vision;

  MissionVisionSection({required this.mission, required this.vision});

  factory MissionVisionSection.fromJson(Map<String, dynamic> json) {
    return MissionVisionSection(
      mission: Mission.fromJson(json['mission']),
      vision: Vision.fromJson(json['vision']),
    );
  }
}

class Mission {
  final String title;
  final String description;

  Mission({required this.title, required this.description});

  factory Mission.fromJson(Map<String, dynamic> json) {
    return Mission(
      title: json['title'],
      description: json['description'],
    );
  }
}

class Vision {
  final String title;
  final String description;

  Vision({required this.title, required this.description});

  factory Vision.fromJson(Map<String, dynamic> json) {
    return Vision(
      title: json['title'],
      description: json['description'],
    );
  }
}

class TeamSection {
  final String title;
  final String description;
  final List<TeamMember> members;

  TeamSection({required this.title, required this.description, required this.members});

  factory TeamSection.fromJson(Map<String, dynamic> json) {
    return TeamSection(
      title: json['title'],
      description: json['description'],
      members: (json['members'] as List).map((i) => TeamMember.fromJson(i)).toList(),
    );
  }
}

class TeamMember {
  final String name;
  final String position;
  final String imageUrl;

  TeamMember({required this.name, required this.position, required this.imageUrl});

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    return TeamMember(
      name: json['name'],
      position: json['position'],
      imageUrl: json['image'] ?? '',
    );
  }
}

class CtaSection {
  final String title;
  final String description;
  final String button1Text;
  final String button2Text;

  CtaSection({required this.title, required this.description, required this.button1Text, required this.button2Text});

  factory CtaSection.fromJson(Map<String, dynamic> json) {
    return CtaSection(
      title: json['title'],
      description: json['description'],
      button1Text: json['button1_text'],
      button2Text: json['button2_text'],
    );
  }
}
