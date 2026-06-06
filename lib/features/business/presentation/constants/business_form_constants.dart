/// Shared pick-list values for create / edit business flows.
class BusinessFormConstants {
  BusinessFormConstants._();

  static const employeeOptions = [
    'Solo founder',
    '2-5',
    '5-10',
    '10-50',
    '50-200',
    '200+',
  ];

  static const stageOptions = [
    'Idea',
    'MVP',
    'Beta / Pilot',
    'Early Revenue',
    'Growth',
    'Scaling',
    'Established',
  ];

  static const stageDescriptions = {
    'Idea': 'Just an idea, no product yet',
    'MVP': 'Minimum viable product built',
    'Beta / Pilot': 'Testing with a small group',
    'Early Revenue': 'First paying customers',
    'Growth': 'Consistent revenue, expanding',
    'Scaling': 'Growing rapidly',
    'Established': 'Stable, profitable business',
  };

  static const lookingForOptions = [
    'Intern',
    'Co-founder',
    'Mentor',
    'Hiring',
    'Raise Fund',
    'Angel Investor',
    'Partnership',
    'Collaboration',
    'Tech Partner',
    'Customer / Client',
  ];

  /// Maps legacy / alias labels to [lookingForOptions] values.
  static const legacyLookingForAliases = {
    'Funding': 'Raise Fund',
    'Invest': 'Raise Fund',
    'Partnerships': 'Partnership',
    'Job / Internship': 'Intern',
    'Jobs': 'Hiring',
    'Co founder': 'Co-founder',
    'Cofounder': 'Co-founder',
    'Tech partner': 'Tech Partner',
    'Customer': 'Customer / Client',
    'Client': 'Customer / Client',
  };

  static String normalizeLookingFor(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return trimmed;
    if (lookingForOptions.contains(trimmed)) return trimmed;
    return legacyLookingForAliases[trimmed] ?? trimmed;
  }

  static List<String> normalizeLookingForList(List<String> values) {
    final normalized = values
        .map(normalizeLookingFor)
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList();
    normalized.sort(
      (a, b) => lookingForOptions.indexOf(a).compareTo(lookingForOptions.indexOf(b)),
    );
    return normalized;
  }

  static const industries = [
    'Technology',
    'Education & EdTech',
    'Finance & FinTech',
    'Health & MedTech',
    'E-Commerce & Retail',
    'Food & Beverage',
    'Sustainability & CleanTech',
    'Infrastructure & Real Estate',
    'Mobility & Logistics',
    'Media & Creative',
    'Marketing & AdTech',
    'HR & Talent',
    'Legal & Compliance',
    'Manufacturing & Deep Tech',
    'Events & Social',
    'Agriculture',
    'Consulting',
    'Other',
  ];

  static const domainsByIndustry = <String, List<String>>{
    'Technology': [
      'Software Development',
      'Artificial Intelligence / ML',
      'Cybersecurity',
      'Cloud Computing',
      'Blockchain / Web3',
      'IoT',
      'AR / VR',
      'Data Analytics',
      'SaaS / Product',
      'DevTools',
      'Other',
    ],
    'Education & EdTech': [
      'E-Learning Platform',
      'Coaching / Tutoring',
      'Skill Development',
      'Test Preparation',
      'Campus Tools',
      'Other',
    ],
    'Finance & FinTech': [
      'Payments / UPI',
      'Investment Platform',
      'Insurance Tech',
      'Accounting',
      'Lending / Credit',
      'Other',
    ],
    'Health & MedTech': [
      'Telemedicine',
      'Mental Health',
      'Fitness & Wellness',
      'Health Monitoring',
      'Medical Devices',
      'Other',
    ],
    'E-Commerce & Retail': [
      'D2C Brand',
      'Marketplace',
      'Supply Chain',
      'Quick Commerce',
      'Fashion & Apparel',
      'Other',
    ],
    'Food & Beverage': [
      'Food Delivery',
      'Cloud Kitchen',
      'Restaurant Tech',
      'Nutrition & Diet',
      'Farm-to-Fork',
      'Other',
    ],
    'Sustainability & CleanTech': [
      'Renewable Energy',
      'Waste Management',
      'Electric Vehicles',
      'AgriTech',
      'Water Technology',
      'Other',
    ],
    'Infrastructure & Real Estate': [
      'Real Estate',
      'Smart Cities',
      'Interior Design',
      'Architecture',
      'Facility Management',
      'Other',
    ],
    'Mobility & Logistics': [
      'Transportation',
      'Last Mile Delivery',
      'Fleet Management',
      'Travel & Tourism',
      'Drone Technology',
      'Other',
    ],
    'Media & Creative': [
      'Content Creation',
      'Gaming',
      'Music / Audio',
      'Video Production',
      'Graphic Design',
      'Other',
    ],
    'Marketing & AdTech': [
      'Digital Marketing',
      'Influencer Marketing',
      'SEO / SEM',
      'PR & Communications',
      'Market Research',
      'Other',
    ],
    'HR & Talent': [
      'Recruitment / HRTech',
      'Freelance Platform',
      'Corporate Training',
      'Payroll Management',
      'Remote Work Tools',
      'Other',
    ],
    'Legal & Compliance': [
      'LegalTech',
      'Compliance Management',
      'IP & Patents',
      'Contract Management',
      'Other',
    ],
    'Manufacturing & Deep Tech': [
      'Robotics',
      '3D Printing',
      'Semiconductor',
      'Aerospace',
      'Defence Tech',
      'Other',
    ],
    'Events & Social': [
      'Event Management',
      'Social Networking',
      'Community Platform',
      'Sports & Recreation',
      'Entertainment',
      'Other',
    ],
    'Agriculture': ['AgriTech', 'Farm Equipment', 'Crop Management', 'Other'],
    'Consulting': ['Strategy', 'IT Consulting', 'Management', 'Other'],
    'Other': ['Other'],
  };
}
