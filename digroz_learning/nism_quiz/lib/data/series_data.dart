import '../models/series_model.dart';

const List<SeriesModel> allSeriesData = [
  // 1. Currency Derivatives
  SeriesModel(
    id: "series1",
    title: "NISM Series I",
    subtitle: "Currency Derivatives Certification",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series1/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series1/booklet_1.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 2. RTA - Corporate
  SeriesModel(
    id: "series2a",
    title: "NISM Series II-A",
    subtitle: "Registrars to an Issue and Share Transfer Agents - Corporate",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series2a/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series2a/booklet_2a.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 50.0,
      negativeMarking: 0.0,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 3. RTA - Mutual Fund
  SeriesModel(
    id: "series2b",
    title: "NISM Series II-B",
    subtitle: "Registrars to an Issue and Share Transfer Agents - Mutual Fund",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series2b/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series2b/booklet_2b.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 50.0,
      negativeMarking: 0.0,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 4. Securities Intermediaries Compliance (Non-Fund)
  SeriesModel(
    id: "series3a",
    title: "NISM Series III-A",
    subtitle: "Securities Intermediaries Compliance (Non-Fund)",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series3a/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series3a/booklet_3a.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 5. Securities Intermediaries Compliance (Fund)
  SeriesModel(
    id: "series3c",
    title: "NISM Series III-C",
    subtitle: "Securities Intermediaries Compliance (Fund)",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series3c/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series3c/booklet_3c.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 6. Interest Rate Derivatives
  SeriesModel(
    id: "series4",
    title: "NISM Series IV",
    subtitle: "Interest Rate Derivatives",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series4/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series4/booklet_4.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 7. Mutual Fund Distributors (English)
  SeriesModel(
    id: "series5a",
    title: "NISM Series V-A",
    subtitle: "Mutual Fund Distributors (English)",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series5a/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series5a/booklet_5a.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 50.0,
      negativeMarking: 0.0,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 8. Mutual Fund Distributors (Hindi)
  SeriesModel(
    id: "series5a_hi",
    title: "NISM Series V-A",
    subtitle: "Mutual Fund Distributors (Hindi)",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series5a_hi/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series5a_hi/booklet_5a_hi.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 50.0,
      negativeMarking: 0.0,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 9. Mutual Fund Foundation
  SeriesModel(
    id: "series5b",
    title: "NISM Series V-B",
    subtitle: "Mutual Fund Foundation",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series5b/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series5b/booklet_5b.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 50,
      totalMarks: 50,
      duration: Duration(minutes: 120),
      passingScore: 50.0,
      negativeMarking: 0.0,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 10. Depository Operations
  SeriesModel(
    id: "series6",
    title: "NISM Series VI",
    subtitle: "Depository Operations",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series6/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series6/booklet_6.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 11. Securities Operations and Risk Management
  SeriesModel(
    id: "series7",
    title: "NISM Series VII",
    subtitle: "Securities Operations and Risk Management",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series7/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series7/booklet_7.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 50.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 12. Equity Derivatives
  SeriesModel(
    id: "series8",
    title: "NISM Series VIII",
    subtitle: "Equity Derivatives",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series8/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series8/booklet_8.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 13. Merchant Banking
  SeriesModel(
    id: "series9",
    title: "NISM Series IX",
    subtitle: "Merchant Banking",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series9/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series9/booklet_9.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 14. Investment Adviser (Level 1)
  SeriesModel(
    id: "series10a",
    title: "NISM Series X-A",
    subtitle: "Investment Adviser (Level 1)",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series10a/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series10a/booklet_10a.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 150,
      totalMarks: 150,
      duration: Duration(minutes: 180),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 3000,
    ),
  ),

  // 15. Investment Adviser (Level 2)
  SeriesModel(
    id: "series10b",
    title: "NISM Series X-B",
    subtitle: "Investment Adviser (Level 2)",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series10b/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series10b/booklet_10b.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 150,
      totalMarks: 150,
      duration: Duration(minutes: 180),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 3000,
    ),
  ),

  // 16. Investment Adviser (Renewal)
  SeriesModel(
    id: "series10c",
    title: "NISM Series X-C",
    subtitle: "Investment Adviser Certification (Renewal)",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series10c/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series10c/booklet_10c.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 50,
      totalMarks: 50,
      duration: Duration(minutes: 60),
      passingScore: 50.0,
      negativeMarking: 0.0,
      validity: "3 Years",
      fees: 2500,
    ),
  ),

  // 17. Common Derivatives (COVERS SERIES I, IV & VIII)
  SeriesModel(
  id: "series13",
  title: "NISM Series XIII",
  subtitle: "Common Derivatives (Covers Series I, IV & VIII)",
  baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/main/series13/",
  indexFilename: "index.json",
  booklets: [
    Booklet(
      title: "Series I - Currency Derivatives",
      url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/main/series1/booklet_1.pdf",
    ),
    Booklet(
      title: "Series IV - Interest Rate Derivatives",
      url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/main/series4/booklet_4.pdf",
    ),
    Booklet(
      title: "Series VIII - Equity Derivatives",
      url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/main/series8/booklet_8.pdf",
    ),
  ],
    examDetails: ExamDetails(
      totalQuestions: 150,
      totalMarks: 150,
      duration: Duration(minutes: 180),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 3000,
    ),
  ),

  // 18. Research Analyst
  SeriesModel(
    id: "series15",
    title: "NISM Series XV",
    subtitle: "Research Analyst",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series15/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series15/booklet_15.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 19. Research Analyst (Renewal)
  SeriesModel(
    id: "series15b",
    title: "NISM Series XV-B",
    subtitle: "Research Analyst Certification (Renewal)",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series15b/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series15b/booklet_15b.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 50,
      totalMarks: 50,
      duration: Duration(minutes: 60),
      passingScore: 50.0,
      negativeMarking: 0.0,
      validity: "3 Years",
      fees: 2500,
    ),
  ),

  // 20. Commodity Derivatives
  SeriesModel(
    id: "series16",
    title: "NISM Series XVI",
    subtitle: "Commodity Derivatives",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series16/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series16/booklet_16.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 21. Alternative Investment Fund Managers
  SeriesModel(
    id: "series19c",
    title: "NISM Series XIX-C",
    subtitle: "Alternative Investment Fund Managers",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series19c/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series19c/booklet_19c.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 150,
      totalMarks: 150,
      duration: Duration(minutes: 180),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 3000,
    ),
  ),

  // 22. Category I and II AIF Managers
  SeriesModel(
    id: "series19d",
    title: "NISM Series XIX-D",
    subtitle: "Category I and II Alternative Investment Fund Managers",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series19d/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series19d/booklet_19d.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 23. Category III AIF Managers
  SeriesModel(
    id: "series19e",
    title: "NISM Series XIX-E",
    subtitle: "Category III Alternative Investment Fund Managers",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series19e/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series19e/booklet_19e.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 24. PMS Distributors
  SeriesModel(
    id: "series21a",
    title: "NISM Series XXI-A",
    subtitle: "Portfolio Management Services (PMS) Distributors",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series21a/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series21a/booklet_21a.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.10,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 25. Portfolio Managers
  SeriesModel(
    id: "series21b",
    title: "NISM Series XXI-B",
    subtitle: "Portfolio Managers",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series21b/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series21b/booklet_21b.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 150,
      totalMarks: 150,
      duration: Duration(minutes: 180),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 3000,
    ),
  ),

  // 26. Retirement Adviser
  SeriesModel(
    id: "series17",
    title: "NISM Series XVII",
    subtitle: "Retirement Adviser",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series17/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series17/booklet_17.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 1500,
    ),
  ),

  // 27. Securities Markets Foundation
  SeriesModel(
    id: "series12",
    title: "NISM Series XII",
    subtitle: "Securities Markets Foundation",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series12/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series12/booklet_12.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.0, // No negative marking
      validity: "3 Years",
      fees: 1770,
    ),
  ),

  // 28. AIF (Category I and II) Distributors
  SeriesModel(
    id: "series19a",
    title: "NISM Series XIX-A",
    subtitle: "Alternative Investment Funds (Category I and II) Distributors",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series19a/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series19a/booklet_19a.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.10, // 10%
      validity: "3 Years",
      fees: 1770,
    ),
  ),

  // 29. AIF (Category III) Distributors
  SeriesModel(
    id: "series19b",
    title: "NISM Series XIX-B",
    subtitle: "Alternative Investment Funds (Category III) Distributors",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series19b/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series19b/booklet_19b.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.10, // 10%
      validity: "3 Years",
      fees: 1770,
    ),
  ),

  // 30. Social Impact Assessors
  SeriesModel(
    id: "series23",
    title: "NISM Series XXIII",
    subtitle: "Social Impact Assessors",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series23/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series23/booklet_23.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 100,
      totalMarks: 100,
      duration: Duration(minutes: 120),
      passingScore: 60.0,
      negativeMarking: 0.25,
      validity: "3 Years",
      fees: 1770,
    ),
  ),

  // 31. AML and CFT Provisions
  SeriesModel(
    id: "series24",
    title: "NISM Series XXIV",
    subtitle: "AML and CFT Provisions in Securities Markets",
    baseUrl: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series24/",
    indexFilename: "index.json",
    booklets: [
      Booklet(
        title: "Official Workbook",
        url: "https://raw.githubusercontent.com/deenmd786/nism-app-data/refs/heads/main/series24/booklet_24.pdf",
      ),
    ],
    examDetails: ExamDetails(
      totalQuestions: 50,
      totalMarks: 50,
      duration: Duration(minutes: 60),
      passingScore: 50.0,
      negativeMarking: 0.0, // No negative marking
      validity: "3 Years",
      fees: 885,
    ),
  ),
];