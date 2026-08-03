import '../../core/utils/seeded_random.dart';

class UserEntity {
  final String id;
  final int index;
  final String firstName;
  final String lastName;
  final int age;
  final String photoLarge;
  final String photoMedium;
  final String photoThumb;
  final String city;
  final String state;
  final int distanceKm;
  final int matchPercentage;
  final int trustPercentage;
  final int replyTimeMin;
  final bool isOnline;
  final bool isVerified;
  final String jobTitle;
  final String height;
  final String relationshipGoal;
  final String neighborhood;
  final String loveLanguage;
  final String religion;
  final String zodiacName;
  final String zodiacTraits;
  final String motherTongue;
  final String communicationStyle;
  final String educationSchool;
  final String educationDegree;
  final String workAs;
  final String workStyle;
  final String ambition;
  final String diet;
  final String drinking;
  final String about;
  final String dream;
  final String dob;
  final String gender;
  final String apiPhotoLarge;
  final String apiPhotoMedium;
  final String apiPhotoThumb;

  UserEntity({
    required this.id,
    required this.index,
    required this.firstName,
    required this.lastName,
    required this.age,
    required this.photoLarge,
    required this.photoMedium,
    required this.photoThumb,
    required this.city,
    required this.state,
    required this.distanceKm,
    required this.matchPercentage,
    required this.trustPercentage,
    required this.replyTimeMin,
    required this.isOnline,
    required this.isVerified,
    required this.jobTitle,
    required this.height,
    required this.relationshipGoal,
    required this.neighborhood,
    required this.loveLanguage,
    required this.religion,
    required this.zodiacName,
    required this.zodiacTraits,
    required this.motherTongue,
    required this.communicationStyle,
    required this.educationSchool,
    required this.educationDegree,
    required this.workAs,
    required this.workStyle,
    required this.ambition,
    required this.diet,
    required this.drinking,
    required this.about,
    required this.dream,
    required this.dob,
    required this.gender,
    required this.apiPhotoLarge,
    required this.apiPhotoMedium,
    required this.apiPhotoThumb,
  });

  factory UserEntity.fromSeeded({
    required String id,
    required int index,
    required String firstName,
    required String lastName,
    required int age,
    required String photoLarge,
    required String photoMedium,
    required String photoThumb,
    required String city,
    required String state,
    required int registeredAge,
    required String dobStr,
    required String gender,
  }) {
    final String seed = id;

    // Curated high quality Unsplash photos
    const List<String> femalePhotoIds = [
      'photo-1494790108377-be9c29b29330',
      'photo-1534528741775-53994a69daeb',
      'photo-1517841905240-472988babdf9',
      'photo-1544005313-94ddf0286df2',
      'photo-1438761681033-6461ffad8d80',
      'photo-1488426862026-3ee34a7d66df',
      'photo-1524504388940-b1c1722653e1',
      'photo-1508214751196-bcfd4ca60f91',
      'photo-1531746020798-e6953c6e8e04',
      'photo-1567532939604-b6b5b0db2604',
      'photo-1573496359142-b8d87734a5a2',
      'photo-1580489944761-15a19d654956',
      'photo-1614283233556-f35b0c801ef1',
      'photo-1607746882042-944635dfe10e',
      'photo-1619380061814-58f03707f082',
    ];

    const List<String> malePhotoIds = [
      'photo-1500648767791-00dcc994a43e',
      'photo-1506794778202-cad84cf45f1d',
      'photo-1507003211169-0a1dd7228f2d',
      'photo-1539571696357-5a69c17a67c6',
      'photo-1500048993953-d23a436266cf',
      'photo-1519085360753-af0119f7cbe7',
      'photo-1522075469751-3a6694fb2f61',
      'photo-1492562080023-ab3db95bfbce',
      'photo-1527980965255-d3b416303d12',
      'photo-1489980508314-941910ded1f4',
      'photo-1501196354995-cbb51c65aaea',
      'photo-1513956589380-bad6acb9b9d4',
    ];

    final String finalPhotoLarge;
    final String finalPhotoMedium;
    final String finalPhotoThumb;

    if (gender.toLowerCase() == 'female') {
      final imgId = femalePhotoIds[index % femalePhotoIds.length];
      finalPhotoLarge = 'https://images.unsplash.com/$imgId?w=1000&auto=format&fit=crop&q=80';
      finalPhotoMedium = 'https://images.unsplash.com/$imgId?w=500&auto=format&fit=crop&q=80';
      finalPhotoThumb = 'https://images.unsplash.com/$imgId?w=150&auto=format&fit=crop&q=80';
    } else {
      final imgId = malePhotoIds[index % malePhotoIds.length];
      finalPhotoLarge = 'https://images.unsplash.com/$imgId?w=1000&auto=format&fit=crop&q=80';
      finalPhotoMedium = 'https://images.unsplash.com/$imgId?w=500&auto=format&fit=crop&q=80';
      finalPhotoThumb = 'https://images.unsplash.com/$imgId?w=150&auto=format&fit=crop&q=80';
    }

    // Seeded Random generation
    final int distanceKm = SeededRandom.getInt(seed, 1, 1, 15);
    final int matchPercentage = SeededRandom.getInt(seed, 2, 65, 98);
    final int trustPercentage = SeededRandom.getInt(seed, 3, 90, 99);
    final int replyTimeMin = SeededRandom.getInt(seed, 4, 1, 15);
    final bool isOnline = SeededRandom.getBool(seed, 5, 0.6);
    final bool isVerified = registeredAge % 2 == 0;

    final String jobTitle = SeededRandom.pickOne(seed, 8, _jobTitles);
    final String height = "5'${SeededRandom.getInt(seed, 9, 3, 6)}\" (${155 + SeededRandom.getInt(seed, 10, 0, 25)}cm)";
    final String relationshipGoal = SeededRandom.pickOne(seed, 11, _relationshipGoals);
    final String neighborhood = SeededRandom.pickOne(seed, 12, _neighborhoods);
    final String loveLanguage = SeededRandom.pickOne(seed, 13, _loveLanguages);
    final String religion = SeededRandom.pickOne(seed, 14, _religions);
    
    final zodiacPair = SeededRandom.pickOne(seed, 15, _zodiacs);
    final String zodiacName = zodiacPair[0];
    final String zodiacTraits = zodiacPair[1];

    final String motherTongue = SeededRandom.pickOne(seed, 16, _tongues);
    final String communicationStyle = SeededRandom.pickOne(seed, 17, _commStyles);
    
    final eduPair = SeededRandom.pickOne(seed, 18, _educations);
    final String educationSchool = eduPair[0];
    final String educationDegree = eduPair[1];

    final String workAs = SeededRandom.pickOne(seed, 19, _jobTitles);
    final String workStyle = SeededRandom.pickOne(seed, 20, _workStyles);
    final String ambition = SeededRandom.pickOne(seed, 21, _ambitionPool);
    final String diet = SeededRandom.pickOne(seed, 22, _diets);
    final String drinking = SeededRandom.pickOne(seed, 23, _drinkingPool);
    final String about = SeededRandom.pickOne(seed, 24, _aboutLines);
    final String dream = SeededRandom.pickOne(seed, 25, _dreams);

    return UserEntity(
      id: id,
      index: index,
      firstName: firstName,
      lastName: lastName,
      age: age,
      photoLarge: finalPhotoLarge,
      photoMedium: finalPhotoMedium,
      photoThumb: finalPhotoThumb,
      city: city,
      state: state,
      distanceKm: distanceKm,
      matchPercentage: matchPercentage,
      trustPercentage: trustPercentage,
      replyTimeMin: replyTimeMin,
      isOnline: isOnline,
      isVerified: isVerified,
      jobTitle: jobTitle,
      height: height,
      relationshipGoal: relationshipGoal,
      neighborhood: neighborhood,
      loveLanguage: loveLanguage,
      religion: religion,
      zodiacName: zodiacName,
      zodiacTraits: zodiacTraits,
      motherTongue: motherTongue,
      communicationStyle: communicationStyle,
      educationSchool: educationSchool,
      educationDegree: educationDegree,
      workAs: workAs,
      workStyle: workStyle,
      ambition: ambition,
      diet: diet,
      drinking: drinking,
      about: about,
      dream: dream,
      dob: dobStr,
      gender: gender,
      apiPhotoLarge: photoLarge,
      apiPhotoMedium: photoMedium,
      apiPhotoThumb: photoThumb,
    );
  }

  // Seeded Pools
  static const List<String> _jobTitles = [
    "Fashion Designer", "Product Designer", "Content Creator", "UX Researcher", "Marketing Lead",
    "Software Engineer", "Photographer", "Architect", "Data Analyst", "Chef", "Journalist",
    "Yoga Instructor", "Nurse", "Entrepreneur", "Graphic Designer"
  ];

  static const List<String> _relationshipGoals = [
    "Serious relationship", "Let's see where it goes", "Long-term partner", "Something casual",
    "Still figuring it out", "Marriage-minded"
  ];

  static const List<String> _neighborhoods = [
    "Koregaon Park", "Bandra West", "Indiranagar", "HSR Layout", "Jubilee Hills",
    "Anna Nagar", "Salt Lake", "Powai", "Vasant Kunj", "Alkapuri"
  ];

  static const List<String> _loveLanguages = [
    "Compliment · Words of affirmation", "Quality Time · Undivided attention", "Acts of Service · Little things",
    "Physical Touch · Hugs & hand-holds", "Gifts · Thoughtful surprises"
  ];

  static const List<String> _religions = [
    "Hindu–Marathi", "Hindu–Punjabi", "Muslim", "Christian", "Sikh", "Jain", "Agnostic", "Spiritual not religious"
  ];

  static const List<List<String>> _zodiacs = [
    ["Scorpio", "Loyal · Passionate · Intuitive"],
    ["Leo", "Bold · Warm · Confident"],
    ["Libra", "Charming · Fair · Social"],
    ["Aries", "Driven · Bold · Direct"],
    ["Pisces", "Dreamy · Kind · Intuitive"],
    ["Gemini", "Witty · Curious · Social"]
  ];

  static const List<String> _tongues = [
    "Marathi", "Hindi", "Tamil", "Telugu", "Bengali", "Kannada", "Gujarati", "Punjabi"
  ];

  static const List<String> _commStyles = [
    "Phone calls over texts", "Texts over calls", "Voice notes mostly", "Video calls preferred"
  ];

  static const List<List<String>> _educations = [
    ["NIFT Pune", "B. Des Fashion Design · 3rd year"],
    ["IIT Bombay", "B.Tech Computer Science"],
    ["St. Xavier's College", "BA Economics"],
    ["NID Ahmedabad", "B. Des Communication Design"],
    ["Delhi University", "BA Psychology"]
  ];

  static const List<String> _workStyles = [
    "Creative · Hybrid", "Analytical · Remote", "Structured · In-office", "Flexible · Freelance"
  ];

  static const List<String> _ambitionPool = [
    "HIGHLY DRIVEN", "STEADY CLIMBER", "WORK-LIFE BALANCED", "BUILDING SOMETHING BIG"
  ];

  static const List<String> _diets = [
    "Vegetarian", "Non-vegetarian", "Vegan", "Eggetarian", "Pescatarian"
  ];

  static const List<String> _drinkingPool = [
    "Socially", "Never", "Occasionally", "Regularly"
  ];

  static const List<String> _aboutLines = [
    "Building products by day, planning my next trek by night. Looking for someone equally driven and equally curious.",
    "Coffee snob, dog parent, and a firm believer that dessert is a food group. Let's swap stories.",
    "Spent the last year chasing sunsets and good conversations. Hoping to find both, plus someone to share them with.",
    "Half creative, half chaos. I make things for a living and laugh way too easily. Bonus points if you can keep up."
  ];

  static const List<String> _dreams = [
    "Launch her own sustainable fashion label — handcrafted, slow fashion made with heart. Also wants to travel to every fashion capital before 30.",
    "Open a small independent bookstore-cafe someday, and read every book on the shelf first.",
    "Direct a documentary that actually changes how people think about something small and overlooked.",
    "Move abroad for two years, learn a new language fluently, and come back with a completely different life to build."
  ];
}
