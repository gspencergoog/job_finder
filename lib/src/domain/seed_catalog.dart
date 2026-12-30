/// Bundled anonymous seed catalog for entry-level physics roles and search tools.
///
/// Contains zero personal or university identifiers.
library;

import 'models.dart';
import 'seed_open_and_plan.dart';

/// Immutable bundled dataset covering 16 concrete roles, 8 tracks, 10 hubs,
/// search resources, resume templates, and hiring-wave milestones.
class SeedCatalog {
  const SeedCatalog();

  /// Default normalized axis positions inherited by custom roles per track.
  static const Map<CareerTrackId, Map<PreferenceAxis, double>> trackDefaults =
      <CareerTrackId, Map<PreferenceAxis, double>>{
        CareerTrackId.hardwareTest: <PreferenceAxis, double>{
          PreferenceAxis.hardwareVsCode: 0.25,
          PreferenceAxis.researchVsProcess: 0.55,
          PreferenceAxis.startupVsEnterprise: 0.70,
          PreferenceAxis.labVsDesk: 0.20,
          PreferenceAxis.commercialVsDefense: 0.15,
        },
        CareerTrackId.opticsPhotonics: <PreferenceAxis, double>{
          PreferenceAxis.hardwareVsCode: 0.20,
          PreferenceAxis.researchVsProcess: 0.45,
          PreferenceAxis.startupVsEnterprise: 0.45,
          PreferenceAxis.labVsDesk: 0.15,
          PreferenceAxis.commercialVsDefense: 0.40,
        },
        CareerTrackId.semiconductors: <PreferenceAxis, double>{
          PreferenceAxis.hardwareVsCode: 0.45,
          PreferenceAxis.researchVsProcess: 0.75,
          PreferenceAxis.startupVsEnterprise: 0.90,
          PreferenceAxis.labVsDesk: 0.30,
          PreferenceAxis.commercialVsDefense: 0.10,
        },
        CareerTrackId.applicationsField: <PreferenceAxis, double>{
          PreferenceAxis.hardwareVsCode: 0.45,
          PreferenceAxis.researchVsProcess: 0.50,
          PreferenceAxis.startupVsEnterprise: 0.75,
          PreferenceAxis.labVsDesk: 0.55,
          PreferenceAxis.commercialVsDefense: 0.15,
        },
        CareerTrackId.aerospaceDefense: <PreferenceAxis, double>{
          PreferenceAxis.hardwareVsCode: 0.45,
          PreferenceAxis.researchVsProcess: 0.65,
          PreferenceAxis.startupVsEnterprise: 0.85,
          PreferenceAxis.labVsDesk: 0.45,
          PreferenceAxis.commercialVsDefense: 0.90,
        },
        CareerTrackId.nationalLabs: <PreferenceAxis, double>{
          PreferenceAxis.hardwareVsCode: 0.35,
          PreferenceAxis.researchVsProcess: 0.15,
          PreferenceAxis.startupVsEnterprise: 0.85,
          PreferenceAxis.labVsDesk: 0.25,
          PreferenceAxis.commercialVsDefense: 0.65,
        },
        CareerTrackId.energyMedical: <PreferenceAxis, double>{
          PreferenceAxis.hardwareVsCode: 0.25,
          PreferenceAxis.researchVsProcess: 0.50,
          PreferenceAxis.startupVsEnterprise: 0.45,
          PreferenceAxis.labVsDesk: 0.20,
          PreferenceAxis.commercialVsDefense: 0.05,
        },
        CareerTrackId.softwareData: <PreferenceAxis, double>{
          PreferenceAxis.hardwareVsCode: 0.95,
          PreferenceAxis.researchVsProcess: 0.55,
          PreferenceAxis.startupVsEnterprise: 0.60,
          PreferenceAxis.labVsDesk: 0.95,
          PreferenceAxis.commercialVsDefense: 0.10,
        },
      };

  /// All 28 seeded roles (16 sample archetypes + 12 verified open 2027 listings).
  List<RoleEntry> get roles => _allSeededRoles;

  /// Original 16 track-archetype sample roles.
  List<RoleEntry> get sampleRoles => _seededRoles;

  /// Twelve verified currently open 2027 listings grouped by salaried physics,
  /// summer research bridges, and hourly/engineering options.
  List<RoleEntry> get openListings => open2027Roles;

  /// Twelve curated West Coast and BS-physics target employers to watch.
  List<TargetEmployer> get targetEmployers => targetEmployersWatchlist;

  /// Fourteen checkable Winter Break and Spring 2027 Action Plan items.
  List<ActionPlanItem> get actionPlanItems => physicsActionPlanItems;

  /// Four generic resume bullet templates grounded in lab automation,
  /// nonlinear modeling, technical communication, and club leadership.
  List<ResumeTemplate> get resumeTemplates => _resumeTemplates;

  /// Practical questions for 15-minute alumni informational chats.
  List<String> get alumniChatPrompts => _alumniChatPrompts;

  /// Employer directories, niche boards, and pre-filled boolean queries.
  List<SearchResource> get searchResources => _searchResources;

  /// Four West Coast corridors plus six major national physics hiring hubs.
  List<GeographicHub> get geographicHubs => _geographicHubs;

  /// Monthly schedule spanning December 2026 through June 2027.
  List<HiringWaveMilestone> get hiringMilestones => _hiringMilestones;
}

const List<RoleEntry> _allSeededRoles = <RoleEntry>[
  ..._seededRoles,
  ...open2027Roles,
];

const List<RoleEntry> _seededRoles = <RoleEntry>[
  // Track 1: Hardware Test, Instrumentation, and Lab Automation
  RoleEntry(
    id: 'tektronix-hardware-test',
    track: CareerTrackId.hardwareTest,
    title: 'Hardware Test or Calibration Engineer',
    company: 'Tektronix',
    location: 'Beaverton, OR',
    isWestCoast: true,
    isDefenseOrClearance: false,
    salaryRange: r'$76k–$92k/yr (est.)',
    workSetting: 'On-site hardware lab',
    typicalSchedule: 'Standard ~40 hrs/wk',
    hiringWindow: 'Fall–Winter & Spring',
    keySkills: <String>[
      'Python',
      'PyVISA',
      'Oscilloscopes',
      'Circuit Debugging',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Tektronix Careers',
        url: 'https://careers.ralliant.com/tektronix/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.20,
      PreferenceAxis.researchVsProcess: 0.65,
      PreferenceAxis.startupVsEnterprise: 0.70,
      PreferenceAxis.labVsDesk: 0.15,
      PreferenceAxis.commercialVsDefense: 0.10,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't1-r1-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Set up oscilloscopes and power supplies on a lab bench.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 't1-r1-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Write Python scripts to sweep voltages, log waveforms, and catch hardware defects before units ship.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.researchVsProcess,
        ],
      ),
      StatementItem(
        id: 't1-r1-s3',
        category: StatementCategory.whyYouFit,
        text: 'PyVISA instrument control and circuit debugging translate directly to day-one bench automation.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 't1-r1-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Mostly on-site in a hardware lab, and work can feel repetitive once a test rig runs smoothly.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.labVsDesk,
          PreferenceAxis.researchVsProcess,
        ],
      ),
    ],
  ),
  RoleEntry(
    id: 'apple-hardware-validation',
    track: CareerTrackId.hardwareTest,
    title: 'Camera or Hardware Validation Engineer',
    company: 'Apple',
    location: 'Cupertino or San Diego, CA',
    isWestCoast: true,
    isDefenseOrClearance: false,
    salaryRange: r'$115k–$145k/yr (est.)',
    workSetting: 'On-site prototype lab',
    typicalSchedule: '45–50+ hrs near product launches',
    hiringWindow: 'Fall–Winter New-Grad',
    keySkills: <String>[
      'Python',
      'Sensor Testing',
      'Data Analysis',
      'Optics / EE',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Apple Careers',
        url: 'https://www.apple.com/careers/us/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.30,
      PreferenceAxis.researchVsProcess: 0.50,
      PreferenceAxis.startupVsEnterprise: 0.95,
      PreferenceAxis.labVsDesk: 0.25,
      PreferenceAxis.commercialVsDefense: 0.10,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't1-r2-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Design bench tests for prototype sensors or cameras and automate measurements in Python.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 't1-r2-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Compare prototype hardware output against physical models.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 't1-r2-s3',
        category: StatementCategory.whyYouFit,
        text: 'Combines hands-on lab setups, Python data pipelines, and modeling noisy sensor behavior.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 't1-r2-s4',
        category: StatementCategory.honestTradeoff,
        text: 'High intensity, tight product deadlines, and strict secrecy around work details.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
    ],
  ),

  // Track 2: Optics, Lasers, and Photonics
  RoleEntry(
    id: 'quartus-optical-engineer',
    track: CareerTrackId.opticsPhotonics,
    title: 'Early-Career Optical Engineer',
    company: 'Quartus Engineering',
    location: 'San Diego, CA',
    isWestCoast: true,
    isDefenseOrClearance: true,
    salaryRange: r'$80k–$98k/yr (est.)',
    workSetting: 'On-site optical lab & office',
    typicalSchedule: 'Standard ~40 hrs/wk',
    hiringWindow: 'Spring Just-in-Time & Year-Round',
    keySkills: <String>[
      'Optics / Zemax',
      'Python / MATLAB',
      'Alignment',
      'Technical Writing',
    ],
    portals: <RolePortal>[
      RolePortal(label: 'Quartus Careers', url: 'https://quartus.com/careers/'),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.25,
      PreferenceAxis.researchVsProcess: 0.40,
      PreferenceAxis.startupVsEnterprise: 0.40,
      PreferenceAxis.labVsDesk: 0.25,
      PreferenceAxis.commercialVsDefense: 0.70,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't2-r3-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Align optical components for aerospace or defense sensors and run tolerance models.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.commercialVsDefense,
        ],
      ),
      StatementItem(
        id: 't2-r3-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Write clear test reports for outside engineering clients.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 't2-r3-s3',
        category: StatementCategory.whyYouFit,
        text: 'Experimental mindset, physical modeling, and clear technical communication fit client projects.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
      StatementItem(
        id: 't2-r3-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Project consulting pace switches topics often; some contracts require U.S. citizenship or clearance.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.commercialVsDefense],
      ),
    ],
  ),
  RoleEntry(
    id: 'nlight-photonics-test',
    track: CareerTrackId.opticsPhotonics,
    title: 'Laser or Photonics Test Engineer',
    company: 'nLIGHT',
    location: 'Camas, WA (Portland metro)',
    isWestCoast: true,
    isDefenseOrClearance: false,
    salaryRange: r'$76k–$94k/yr (est.)',
    workSetting: 'On-site laser & manufacturing lab',
    typicalSchedule: 'Standard ~40 hrs/wk',
    hiringWindow: 'Spring Just-in-Time & Year-Round',
    keySkills: <String>[
      'Laser Diagnostics',
      'Python / LabVIEW',
      'Thermal / Power Test',
      'Optics',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'nLIGHT Careers',
        url: 'https://www.nlight.net/careers',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.15,
      PreferenceAxis.researchVsProcess: 0.60,
      PreferenceAxis.startupVsEnterprise: 0.55,
      PreferenceAxis.labVsDesk: 0.10,
      PreferenceAxis.commercialVsDefense: 0.30,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't2-r4-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Characterize high-power semiconductor or fiber lasers and monitor beam quality and power.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 't2-r4-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Troubleshoot hardware failures alongside manufacturing teams.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 't2-r4-s3',
        category: StatementCategory.whyYouFit,
        text: 'Lab debugging, electrical-thermal intuition, and automated data logging match directly.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 't2-r4-s4',
        category: StatementCategory.honestTradeoff,
        text: 'On-site manufacturing lab setting with strict laser safety protocols.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.labVsDesk],
      ),
    ],
  ),

  // Track 3: Semiconductors and Precision Measurement
  RoleEntry(
    id: 'amat-lam-field-service',
    track: CareerTrackId.semiconductors,
    title: 'Field Service Engineer (New-Grad Rotational)',
    company: 'Applied Materials / Lam Research',
    location: 'Santa Clara or Fremont, CA; Hillsboro, OR',
    isWestCoast: true,
    isDefenseOrClearance: false,
    salaryRange: r'$82k–$102k/yr (est.)',
    workSetting: 'On-site cleanroom & customer fabs',
    typicalSchedule: 'Compressed shifts or on-call rotations',
    hiringWindow: 'Fall–Winter New-Grad',
    keySkills: <String>[
      'Vacuum / RF / EE',
      'Root-Cause Debug',
      'Schematics',
      'Customer Comms',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Applied Materials Careers',
        url: 'https://careers.appliedmaterials.com/careers',
      ),
      RolePortal(
        label: 'Lam Research Careers',
        url: 'https://careers.lamresearch.com/careers',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.20,
      PreferenceAxis.researchVsProcess: 0.75,
      PreferenceAxis.startupVsEnterprise: 0.90,
      PreferenceAxis.labVsDesk: 0.10,
      PreferenceAxis.commercialVsDefense: 0.10,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't3-r5-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Suit up for a cleanroom and diagnose electrical or vacuum faults on multi-million-dollar chip tools.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 't3-r5-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Work directly with fab engineers to bring customer tools back online.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 't3-r5-s3',
        category: StatementCategory.whyYouFit,
        text: 'Calm hardware troubleshooting paired with student-organization leadership fits customer-facing fab teams.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
      StatementItem(
        id: 't3-r5-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Cleanroom bunny suits, shift schedules or on-call rotations, and possible regional travel.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.labVsDesk],
      ),
    ],
  ),
  RoleEntry(
    id: 'intel-asml-process-metrology',
    track: CareerTrackId.semiconductors,
    title: 'Process or Precision Measurement Engineer',
    company: 'Intel / ASML',
    location: 'Hillsboro, OR; Folsom or San Diego, CA',
    isWestCoast: true,
    isDefenseOrClearance: false,
    salaryRange: r'$86k–$108k/yr (est.)',
    workSetting: 'Hybrid office & cleanroom',
    typicalSchedule: '40 hrs or compressed 12-hr fab shifts',
    hiringWindow: 'Fall–Winter New-Grad',
    keySkills: <String>[
      'Python / JMP',
      'Statistics / SPC',
      'Metrology',
      'Experiment Design',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Intel Jobs',
        url: 'https://intel.wd1.myworkdayjobs.com/External',
      ),
      RolePortal(label: 'ASML Careers', url: 'https://www.asml.com/en/careers'),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.65,
      PreferenceAxis.researchVsProcess: 0.80,
      PreferenceAxis.startupVsEnterprise: 0.95,
      PreferenceAxis.labVsDesk: 0.55,
      PreferenceAxis.commercialVsDefense: 0.10,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't3-r6-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Analyze large wafer measurement datasets in Python and hunt for subtle yield drops.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 't3-r6-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Tune chip-patterning, lithography, or etch process recipes.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 't3-r6-s3',
        category: StatementCategory.whyYouFit,
        text: 'Statistical analysis of noisy measurements and physical intuition over complex systems.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 't3-r6-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Large corporate structure; some fab process roles use compressed 12-hour shift rotations.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
    ],
  ),

  // Track 4: Technical Applications and Customer-Facing Engineering
  RoleEntry(
    id: 'keysight-applications',
    track: CareerTrackId.applicationsField,
    title: 'Applications Engineer',
    company: 'Keysight Technologies',
    location: 'Santa Rosa, CA',
    isWestCoast: true,
    isDefenseOrClearance: false,
    salaryRange: r'$82k–$100k/yr (est.)',
    workSetting: 'Hybrid (demo lab + office)',
    typicalSchedule: 'Standard ~40 hrs/wk',
    hiringWindow: 'Fall–Winter New-Grad',
    keySkills: <String>[
      'PyVISA',
      'RF & Scopes',
      'Demo Test Rigs',
      'Customer Training',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Keysight Jobs',
        url: 'https://jobs.keysight.com/external',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.35,
      PreferenceAxis.researchVsProcess: 0.50,
      PreferenceAxis.startupVsEnterprise: 0.75,
      PreferenceAxis.labVsDesk: 0.45,
      PreferenceAxis.commercialVsDefense: 0.15,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't4-r7-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Help outside engineers solve tough test problems with oscilloscopes, RF gear, and PyVISA software.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 't4-r7-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Build demo test rigs and write short technical application guides.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.labVsDesk,
          PreferenceAxis.researchVsProcess,
        ],
      ),
      StatementItem(
        id: 't4-r7-s3',
        category: StatementCategory.whyYouFit,
        text: 'Directly uses PyVISA and electronics lab experience while rewarding multi-year club leadership.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 't4-r7-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Less ownership of one long-term R&D project; requires answering customer requests on deadlines.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
    ],
  ),
  RoleEntry(
    id: 'mathworks-edg',
    track: CareerTrackId.applicationsField,
    title: 'Engineering Development Group Associate',
    company: 'MathWorks',
    location: 'Natick, MA or California offices',
    isWestCoast: true,
    isDefenseOrClearance: false,
    salaryRange: r'$92k–$112k/yr (est.)',
    workSetting: 'Hybrid office',
    typicalSchedule: 'Standard ~40 hrs/wk',
    hiringWindow: 'Fall–Winter New-Grad',
    keySkills: <String>[
      'MATLAB / Simulink',
      'Python / C++',
      'Numerical Modeling',
      'Customer Support',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'MathWorks EDG',
        url: 'https://www.mathworks.com/company/jobs/students/edg.html',
      ),
      RolePortal(
        label: 'MathWorks Jobs',
        url: 'https://www.mathworks.com/company/jobs/opportunities/index.html',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.75,
      PreferenceAxis.researchVsProcess: 0.55,
      PreferenceAxis.startupVsEnterprise: 0.80,
      PreferenceAxis.labVsDesk: 0.80,
      PreferenceAxis.commercialVsDefense: 0.10,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't4-r8-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Spend half your time helping engineers debug MATLAB or Simulink physics models.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 't4-r8-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Spend the other half on rotational software or engineering projects inside MathWorks.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 't4-r8-s3',
        category: StatementCategory.whyYouFit,
        text: 'Computational modeling plus communication skills; built for new graduates exploring specialties.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 't4-r8-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Main hub is in Massachusetts, and the first year includes a heavy technical support load.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
    ],
  ),

  // Track 5: Aerospace, Space, and Systems Engineering
  RoleEntry(
    id: 'blueorigin-spacex-test',
    track: CareerTrackId.aerospaceDefense,
    title: 'New Graduate Test Engineer',
    company: 'Blue Origin / SpaceX',
    location: 'Kent or Redmond, WA; Hawthorne, CA',
    isWestCoast: true,
    isDefenseOrClearance: true,
    salaryRange: r'$92k–$118k/yr (est.)',
    workSetting: 'On-site test stand & hardware bay',
    typicalSchedule: '45–55+ hrs near test milestones',
    hiringWindow: 'Fall–Winter New-Grad',
    keySkills: <String>[
      'Python Telemetry',
      'DAQ & Sensors',
      'Hardware Qualification',
      'ITAR Eligible',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Blue Origin Careers',
        url: 'https://www.blueorigin.com/careers',
      ),
      RolePortal(
        label: 'SpaceX Careers',
        url: 'https://www.spacex.com/careers',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.25,
      PreferenceAxis.researchVsProcess: 0.55,
      PreferenceAxis.startupVsEnterprise: 0.75,
      PreferenceAxis.labVsDesk: 0.15,
      PreferenceAxis.commercialVsDefense: 0.80,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't5-r9-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Wire instrumentation on rocket or satellite hardware and run qualification tests.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 't5-r9-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Write Python scripts to check live sensor telemetry and catch anomalies.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 't5-r9-s3',
        category: StatementCategory.whyYouFit,
        text: 'Direct bridge from automated lab benches, hardware debugging, and first-principles diagnosis.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 't5-r9-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Fast pace with long hours near launch or test milestones; requires U.S. person status under ITAR.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.commercialVsDefense],
      ),
    ],
  ),
  RoleEntry(
    id: 'northrop-lockheed-modsim',
    track: CareerTrackId.aerospaceDefense,
    title: 'Associate Modeling & Simulation Systems Engineer',
    company: 'Northrop Grumman / Lockheed Martin',
    location: 'Redondo Beach, El Segundo, Sunnyvale, or San Diego, CA',
    isWestCoast: true,
    isDefenseOrClearance: true,
    salaryRange: r'$82k–$100k/yr (est.)',
    workSetting: 'On-site or hybrid engineering campus',
    typicalSchedule: '9/80 (every other Friday off)',
    hiringWindow: 'Fall–Winter New-Grad',
    keySkills: <String>[
      'Python / MATLAB',
      'Physics Simulation',
      'Systems Verification',
      'Clearance Eligible',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Northrop Grumman Careers',
        url: 'https://www.northropgrumman.com/careers',
      ),
      RolePortal(
        label: 'Lockheed Martin Careers',
        url: 'https://www.lockheedmartin.com/en-us/careers/index.html',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.70,
      PreferenceAxis.researchVsProcess: 0.75,
      PreferenceAxis.startupVsEnterprise: 0.95,
      PreferenceAxis.labVsDesk: 0.75,
      PreferenceAxis.commercialVsDefense: 0.95,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't5-r10-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Build Python or MATLAB simulations of spacecraft sensors or flight systems and check requirements.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 't5-r10-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Review test data with multidisciplinary engineering teams on steady 9/80 schedules.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 't5-r10-s3',
        category: StatementCategory.whyYouFit,
        text: 'Mirrors computational physical modeling with structured mentorship and predictable 40-hour weeks.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
      StatementItem(
        id: 't5-r10-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Defense industry focus, security clearance paperwork, and slower corporate pace.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.commercialVsDefense,
          PreferenceAxis.startupVsEnterprise,
        ],
      ),
    ],
  ),

  // Track 6: National Laboratories and Applied Research Centers
  RoleEntry(
    id: 'national-lab-postbacc',
    track: CareerTrackId.nationalLabs,
    title: 'Post-Baccalaureate Research Associate / Technologist',
    company: 'LLNL / LBNL / Sandia California',
    location: 'Livermore or Berkeley, CA',
    isWestCoast: true,
    isDefenseOrClearance: true,
    salaryRange: r'$62k–$80k/yr (est.)',
    workSetting: 'On-site research laboratory',
    typicalSchedule: 'Standard ~40 hrs/wk (9/80 at some labs)',
    hiringWindow: 'Fall–Spring & Rolling',
    keySkills: <String>[
      'Experimental Physics',
      'Python DAQ',
      'Vacuum / Lasers',
      'Error Analysis',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'LLNL Careers',
        url: 'https://www.llnl.gov/join-our-team/careers',
      ),
      RolePortal(label: 'LBNL Careers', url: 'https://jobs.lbl.gov/'),
      RolePortal(
        label: 'Sandia Careers',
        url: 'https://www.sandia.gov/careers/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.30,
      PreferenceAxis.researchVsProcess: 0.10,
      PreferenceAxis.startupVsEnterprise: 0.85,
      PreferenceAxis.labVsDesk: 0.20,
      PreferenceAxis.commercialVsDefense: 0.65,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't6-r11-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Support staff scientists on laser, plasma, accelerator, or instrumentation experiments.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.researchVsProcess,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 't6-r11-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Maintain lab gear, automate data capture, and plot experimental runs.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 't6-r11-s3',
        category: StatementCategory.whyYouFit,
        text: 'Closest cultural match to undergraduate research while testing the waters before grad school.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 't6-r11-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Lower starting pay than big tech; some terms last 1 to 2 years and LLNL/Sandia roles often require clearances.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.commercialVsDefense],
      ),
    ],
  ),
  RoleEntry(
    id: 'jhuapl-jpl-instrumentation',
    track: CareerTrackId.nationalLabs,
    title: 'New Grad Physicist or Instrumentation Engineer',
    company: 'JHU Applied Physics Lab / NASA JPL',
    location: 'Laurel, MD (DC metro) or Pasadena, CA',
    isWestCoast: true,
    isDefenseOrClearance: true,
    salaryRange: r'$82k–$104k/yr (est.)',
    workSetting: 'On-site or hybrid applied research campus',
    typicalSchedule: 'Standard ~40 hrs/wk (9/80 common)',
    hiringWindow: 'Fall–Winter New-Grad',
    keySkills: <String>[
      'Scientific Python',
      'Instrument Calibration',
      'Monte Carlo',
      'Technical Reports',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'JHU APL Careers',
        url: 'https://www.jhuapl.edu/careers',
      ),
      RolePortal(label: 'NASA JPL Careers', url: 'https://www.jpl.jobs/'),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.40,
      PreferenceAxis.researchVsProcess: 0.20,
      PreferenceAxis.startupVsEnterprise: 0.85,
      PreferenceAxis.labVsDesk: 0.35,
      PreferenceAxis.commercialVsDefense: 0.65,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't6-r12-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Build and test spaceflight or applied-physics instruments and run Monte Carlo simulations.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.researchVsProcess,
        ],
      ),
      StatementItem(
        id: 't6-r12-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Collaborate with PhD researchers in a campus-like applied lab setting.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
      StatementItem(
        id: 't6-r12-s3',
        category: StatementCategory.whyYouFit,
        text: 'Combines lab instrumentation, scientific Python, and clear technical writing.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 't6-r12-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Highly competitive applicant pools and slower hiring tied to federal funding cycles.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
    ],
  ),

  // Track 7: Fusion, Clean Energy, and Medical Hardware
  RoleEntry(
    id: 'fusion-rd-test-engineer',
    track: CareerTrackId.energyMedical,
    title: 'R&D or Product Validation Test Engineer',
    company: 'Helion / Zap Energy / TAE Technologies',
    location: 'Everett, WA; Foothill Ranch or San Diego, CA',
    isWestCoast: true,
    isDefenseOrClearance: false,
    salaryRange: r'$85k–$110k/yr (est.)',
    workSetting: 'On-site high-bay test facility',
    typicalSchedule: '40–50 hrs; longer during shot campaigns',
    hiringWindow: 'Spring Just-in-Time & Year-Round',
    keySkills: <String>[
      'Pulsed Power / LRC',
      'PyVISA / DAQ',
      'Python Analysis',
      'Diagnostics',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Helion Energy',
        url: 'https://www.helionenergy.com/careers',
      ),
      RolePortal(label: 'Zap Energy', url: 'https://www.zapenergy.com/careers'),
      RolePortal(label: 'TAE Technologies', url: 'https://tae.com/careers/'),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.20,
      PreferenceAxis.researchVsProcess: 0.25,
      PreferenceAxis.startupVsEnterprise: 0.20,
      PreferenceAxis.labVsDesk: 0.15,
      PreferenceAxis.commercialVsDefense: 0.05,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't7-r13-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Test pulsed-power electronics, magnetic coils, or vacuum diagnostics for fusion prototypes.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 't7-r13-s2',
        category: StatementCategory.typicalTuesday,
        text:
            'Analyze experimental shot data in Python between test campaigns.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 't7-r13-s3',
        category: StatementCategory.whyYouFit,
        text: 'High-voltage LRC circuit intuition connects to pulsed power and PyVISA fits diagnostic benches.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 't7-r13-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Startup risk, loud hardware test bays, and long days during experimental campaigns.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
    ],
  ),
  RoleEntry(
    id: 'medtech-test-health-physics',
    track: CareerTrackId.energyMedical,
    title: 'Medical Device Test Engineer or Health Physicist',
    company: 'Varian / Medtronic / Hospital Systems',
    location: 'Palo Alto or Irvine, CA; Seattle, WA; nationwide',
    isWestCoast: true,
    isDefenseOrClearance: false,
    salaryRange: r'$80k–$100k/yr (est.)',
    workSetting: 'On-site device lab or clinical facility',
    typicalSchedule: 'Standard ~40 hrs/wk',
    hiringWindow: 'Fall–Spring & Year-Round',
    keySkills: <String>[
      'Verification Testing',
      'Radiation / Safety',
      'Calibration',
      'FDA Documentation',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Siemens Healthineers / Varian',
        url: 'https://careers.siemens-healthineers.com/global/en',
      ),
      RolePortal(
        label: 'Medtronic Careers',
        url: 'https://medtronic.wd1.myworkdayjobs.com/medtroniccareers',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.35,
      PreferenceAxis.researchVsProcess: 0.85,
      PreferenceAxis.startupVsEnterprise: 0.80,
      PreferenceAxis.labVsDesk: 0.30,
      PreferenceAxis.commercialVsDefense: 0.05,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't7-r14-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Run verification tests on radiation therapy machines or medical sensors and document compliance.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.researchVsProcess,
        ],
      ),
      StatementItem(
        id: 't7-r14-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Monitor radiation safety and calibration accuracy in clinical or device labs.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.labVsDesk],
      ),
      StatementItem(
        id: 't7-r14-s3',
        category: StatementCategory.whyYouFit,
        text: 'Rigorous measurement discipline, electronics familiarity, and tangible human impact.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.commercialVsDefense],
      ),
      StatementItem(
        id: 't7-r14-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Heavy FDA regulatory documentation means slower iteration and more paperwork than R&D.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
    ],
  ),

  // Track 8: Software, Data Analytics, and Quantitative Roles
  RoleEntry(
    id: 'scientific-programmer',
    track: CareerTrackId.softwareData,
    title: 'Scientific Programmer or Junior Software Engineer',
    company: 'Robotics, Simulation, or Instrument Companies',
    location: 'Bay Area, Seattle, Portland, or hybrid nationwide',
    isWestCoast: true,
    isDefenseOrClearance: false,
    salaryRange: r'$85k–$115k/yr (est.)',
    workSetting: 'Hybrid or remote desk',
    typicalSchedule: 'Standard ~40 hrs/wk',
    hiringWindow: 'Fall–Spring & Year-Round',
    keySkills: <String>[
      'Python / C++',
      'Git & Testing',
      'Numerical Algorithms',
      'Data Pipelines',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'LinkedIn Query',
        url: 'https://www.linkedin.com/jobs/search/?keywords=%22Scientific%20Programmer%22%20OR%20%22Junior%20Software%20Engineer%22%20%22Python%22%20%22Physics%22',
        isSearchQuery: true,
      ),
      RolePortal(
        label: 'Built In Search',
        url: 'https://builtin.com/jobs?search=scientific+python+physics',
        isSearchQuery: true,
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.90,
      PreferenceAxis.researchVsProcess: 0.50,
      PreferenceAxis.startupVsEnterprise: 0.55,
      PreferenceAxis.labVsDesk: 0.90,
      PreferenceAxis.commercialVsDefense: 0.15,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't8-r15-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Write and test Python or C++ code for data pipelines, sensor drivers, or physics simulations.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 't8-r15-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Review code with teammates and ship software updates in hybrid or remote teams.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.labVsDesk],
      ),
      StatementItem(
        id: 't8-r15-s3',
        category: StatementCategory.whyYouFit,
        text: 'Already wrote Python to model nonlinear dynamics and control instruments over PyVISA.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 't8-r15-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Interviews often include live coding tests; requires extra Git, testing, and data-structures prep.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
    ],
  ),
  RoleEntry(
    id: 'data-risk-analyst',
    track: CareerTrackId.softwareData,
    title: 'Junior Data Analyst or Quantitative Risk Analyst',
    company: 'Tech, Energy, Insurance, or Finance Teams',
    location: 'Major metros nationwide (often hybrid)',
    isWestCoast: false,
    isDefenseOrClearance: false,
    salaryRange: r'$72k–$96k/yr (est.)',
    workSetting: 'Hybrid or remote office',
    typicalSchedule: 'Standard ~40 hrs/wk',
    hiringWindow: 'Fall–Spring & Year-Round',
    keySkills: <String>[
      'Python / Pandas',
      'SQL',
      'Statistics & Modeling',
      'Dashboards',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'LinkedIn Query',
        url: 'https://www.linkedin.com/jobs/search/?keywords=%22Data%20Analyst%22%20OR%20%22Risk%20Analyst%22%20%22Entry%20Level%22%20%22Python%22%20%22Physics%22',
        isSearchQuery: true,
      ),
      RolePortal(
        label: 'Indeed Query',
        url: 'https://www.indeed.com/jobs?q=%22Data+Analyst%22+OR+%22Risk+Analyst%22+Physics+Python+%22Entry+Level%22',
        isSearchQuery: true,
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 1.0,
      PreferenceAxis.researchVsProcess: 0.65,
      PreferenceAxis.startupVsEnterprise: 0.70,
      PreferenceAxis.labVsDesk: 0.95,
      PreferenceAxis.commercialVsDefense: 0.10,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't8-r16-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Pull datasets with SQL and Python, clean noisy values, and run statistical models.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 't8-r16-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Build dashboards and present quantitative recommendations to business leaders.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 't8-r16-s3',
        category: StatementCategory.whyYouFit,
        text: 'Estimating unknown parameters, filtering noisy data, and presenting clear plots translate directly.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 't8-r16-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Farther from physical science; daily work centers on business metrics rather than hardware.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
    ],
  ),
];

const List<ResumeTemplate> _resumeTemplates = <ResumeTemplate>[
  ResumeTemplate(
    id: 'hardware-test',
    trackAngle: 'Hardware Test & Instrumentation',
    defaultBullet: 'Automated data collection for a nonlinear LRC circuit bench using Python and PyVISA to control a programmable function generator and power supply.',
    skillsToHighlight: <String>[
      'Python',
      'PyVISA',
      'Oscilloscopes',
      'LRC Circuits',
      'Automated Test Benches',
      'Hardware Debugging',
    ],
  ),
  ResumeTemplate(
    id: 'modeling-data',
    trackAngle: 'Modeling, Simulation & Data',
    defaultBullet: 'Built a nonlinear Python computational model for a temperature-dependent circuit, estimated unknown physical parameters, and matched predictions to noisy, instrument-limited lab data.',
    skillsToHighlight: <String>[
      'Python',
      'Curve Fitting',
      'Parameter Estimation',
      'Error Analysis',
      'Numerical Modeling',
      'Data Visualization',
    ],
  ),
  ResumeTemplate(
    id: 'applications-systems',
    trackAngle: 'Applications & Systems Engineering',
    defaultBullet: 'Resolved PyVISA instrument communication bugs across vendor manuals, worked around low-current measurement limits, and presented experimental findings at an undergraduate research symposium.',
    skillsToHighlight: <String>[
      'Vendor Manual Debugging',
      'Sensor Characterization',
      'Technical Presentations',
      'Cross-Functional Troubleshooting',
      'Test Documentation',
    ],
  ),
  ResumeTemplate(
    id: 'leadership',
    trackAngle: 'Leadership & Teamwork (Any Track)',
    defaultBullet: 'Led an undergraduate Physics Club for three years (two years as President, one year as Vice President), organizing technical projects, outreach, and student events.',
    skillsToHighlight: <String>[
      'Team Leadership',
      'Event Coordination',
      'Technical Communication',
      'Peer Mentoring',
      'Project Organization',
    ],
  ),
];

const List<String> _alumniChatPrompts = <String>[
  'What does an ordinary, non-exciting Tuesday look like in your job?',
  'Which skills from your physics classes or lab projects actually show up at work?',
  'What surprised you most during your first six months on the team?',
  'What entry-level job titles should I search if I want work similar to yours?',
];

const List<SearchResource> _searchResources = <SearchResource>[
  SearchResource(
    title: 'AIP Who\'s Hiring Physics Bachelors',
    subtitle:
        'Interactive state map (start with CA, WA, OR) listing real employers.',
    url: 'https://www.aip.org/statistics/whos-hiring-physics-bachelors',
    category: 'Employer Directories',
  ),
  SearchResource(
    title: 'AIP & SPS Student Career Resources',
    subtitle: 'Guides and career pathways translating physics labs into industry roles.',
    url: 'https://students.aip.org/careers',
    category: 'Employer Directories',
  ),
  SearchResource(
    title: 'APS Physics Jobs',
    subtitle:
        'Filter for Bachelor\'s degree and industry or government openings.',
    url: 'https://www.apsphysicsjobs.com/',
    category: 'Niche Job Boards',
  ),
  SearchResource(
    title: 'Physics Today Jobs',
    subtitle:
        'Broad physics, engineering, lab, and technical industry listings.',
    url: 'https://jobs.physicstoday.org/',
    category: 'Niche Job Boards',
  ),
  SearchResource(
    title: 'SPS Jobs (Undergrad & BS Physics)',
    subtitle:
        'Entry-level physics, lab technologist, and early-career openings.',
    url: 'https://spsjobs.aip.org/',
    category: 'Niche Job Boards',
  ),
  SearchResource(
    title: 'SPIE Optics & Photonics Career Center',
    subtitle: 'Lasers, imaging, optical testing, and metrology openings.',
    url: 'https://spie.org/careercenter',
    category: 'Niche Job Boards',
  ),
  SearchResource(
    title: 'Optica Work in Optics',
    subtitle: 'Dedicated job board for optics, laser, and photonics employers.',
    url: 'https://workinoptics.com/',
    category: 'Niche Job Boards',
  ),
  SearchResource(
    title: 'AIAA Aerospace Career Center',
    subtitle: 'Aerospace, propulsion, modeling, and systems engineering roles.',
    url: 'https://careercenter.aiaa.org/',
    category: 'Niche Job Boards',
  ),
  SearchResource(
    title: 'ChipPath (SEMI / NNME Semiconductor Jobs)',
    subtitle:
        'Live microelectronics, chip fab, metrology, and equipment openings.',
    url: 'https://nnme.org/chippath/',
    category: 'Niche Job Boards',
  ),
  SearchResource(
    title: 'AcademicJobsOnline (National Lab & University Physics)',
    subtitle: 'Salaried Scientific Engineering Associate and Post-Bacc postings at LBNL, UC labs, and universities.',
    url: 'https://academicjobsonline.org/',
    category: 'Niche Job Boards',
  ),
  SearchResource(
    title: 'CalCareers (CA Junior Health Physicist)',
    subtitle: 'Continuous civil-service exam and salaried radiation safety roles for BS Physics grads.',
    url: 'https://calcareers.ca.gov/',
    category: 'Niche Job Boards',
  ),
  SearchResource(
    title: 'USAJOBS (NIST, NOAA, NASA, Federal Labs)',
    subtitle: 'Federal physics and engineering openings (uses detailed federal resume).',
    url: 'https://www.usajobs.gov/',
    category: 'Niche Job Boards',
  ),
  SearchResource(
    title: 'LinkedIn: Hardware / Optical / Systems + Physics',
    subtitle: '("Test Engineer" OR "Optical Engineer" OR "Systems Engineer") AND "Physics" AND New Grad',
    url: 'https://www.linkedin.com/jobs/search/?keywords=%28%22Test%20Engineer%22%20OR%20%22Optical%20Engineer%22%20OR%20%22Systems%20Engineer%22%29%20AND%20%22Physics%22%20AND%20%28%22Entry%20Level%22%20OR%20%22New%20Grad%22%20OR%20%22University%22%29',
    category: 'Smart Boolean Queries',
  ),
  SearchResource(
    title: 'LinkedIn: Process / Metrology / Applications + Physics',
    subtitle: '("Process Engineer" OR "Metrology" OR "Applications Engineer") AND "Physics" AND BS',
    url: 'https://www.linkedin.com/jobs/search/?keywords=%28%22Process%20Engineer%22%20OR%20%22Metrology%22%20OR%20%22Applications%20Engineer%22%29%20AND%20%22Physics%22%20AND%20%28%22BS%22%20OR%20%22Bachelor%22%29',
    category: 'Smart Boolean Queries',
  ),
  SearchResource(
    title: 'LinkedIn: Data / Modeling & Simulation + Physics',
    subtitle: '("Data Analyst" OR "Modeling and Simulation" OR "Scientific") AND "Physics" AND Junior',
    url: 'https://www.linkedin.com/jobs/search/?keywords=%28%22Data%20Analyst%22%20OR%20%22Modeling%20and%20Simulation%22%20OR%20%22Scientific%22%29%20AND%20%22Physics%22%20AND%20%28%22Junior%22%20OR%20%22Associate%22%29',
    category: 'Smart Boolean Queries',
  ),
];

const List<GeographicHub> _geographicHubs = <GeographicHub>[
  GeographicHub(
    name: 'Bay Area & Silicon Valley',
    region: 'California',
    isWestCoast: true,
    strengths: 'Semiconductor equipment, lasers/optics, hardware validation, climate tech, plus LLNL, LBNL, SLAC, and Sandia.',
  ),
  GeographicHub(
    name: 'Southern California',
    region: 'LA, Pasadena, OC, San Diego, CA',
    isWestCoast: true,
    strengths: 'Aerospace and space systems, NASA JPL, defense primes, ASML San Diego, optics firms, and med-tech.',
  ),
  GeographicHub(
    name: 'Seattle & Puget Sound',
    region: 'Washington',
    isWestCoast: true,
    strengths: 'Aerospace (Blue Origin, Boeing), fusion/quantum startups, hardware/software tech, UW APL, and PNNL.',
  ),
  GeographicHub(
    name: 'Portland & Hillsboro',
    region: 'Oregon / SW Washington',
    isWestCoast: true,
    strengths: 'Intel R&D hub, semiconductor equipment suppliers, Tektronix metrology, and photonics shops (nLIGHT).',
  ),
  GeographicHub(
    name: 'Denver & Boulder',
    region: 'Colorado',
    isWestCoast: false,
    strengths: 'Aerospace, quantum hardware startups, NIST, and NREL.',
  ),
  GeographicHub(
    name: 'Boston & Cambridge',
    region: 'Massachusetts',
    isWestCoast: false,
    strengths:
        'Photonics, robotics, biotech devices, MathWorks, and MIT Lincoln Lab.',
  ),
  GeographicHub(
    name: 'Tucson & Phoenix',
    region: 'Arizona',
    isWestCoast: false,
    strengths:
        'Optical engineering firms and major semiconductor fabrication plants.',
  ),
  GeographicHub(
    name: 'Albuquerque & Los Alamos',
    region: 'New Mexico',
    isWestCoast: false,
    strengths: 'Sandia National Labs, LANL, and laser/optics companies.',
  ),
  GeographicHub(
    name: 'Austin',
    region: 'Texas',
    isWestCoast: false,
    strengths:
        'Semiconductors, hardware test instrumentation, and space startups.',
  ),
  GeographicHub(
    name: 'Washington, D.C. Metro',
    region: 'Maryland / Virginia / DC',
    isWestCoast: false,
    strengths: 'JHU Applied Physics Lab, NASA Goddard, NIST, and technical consulting.',
  ),
];

const List<HiringWaveMilestone> _hiringMilestones = <HiringWaveMilestone>[
  HiringWaveMilestone(
    timeframe: 'Wave 1: Sep 2026 – Feb 2027 (New-Grad Pipelines)',
    goal: 'Catch structured new-grad programs before winter close',
    actions: 'Aerospace primes, semiconductor giants, large tech, national lab post-bacc programs, and rotational engineering tracks.',
  ),
  HiringWaveMilestone(
    timeframe: 'Wave 2: Feb 2027 – May 2027 (Just-in-Time Hiring)',
    goal: 'Apply to teams hiring 1 to 3 months before start',
    actions: 'Mid-sized engineering firms, optics/sensor companies, fusion/climate startups, and university R&D labs.',
  ),
  HiringWaveMilestone(
    timeframe: 'December 2026',
    goal: 'Explore and sort',
    actions: 'Rate the 16 seeded roles, tag green/red duties, and pick 2 to 3 finalist tracks.',
  ),
  HiringWaveMilestone(
    timeframe: 'January 2027',
    goal: 'Draft track resumes and catch winter pipelines',
    actions: 'Build 2 to 3 tailored one-page resumes, apply to open new-grad and national lab postings, and message 5 alumni.',
  ),
  HiringWaveMilestone(
    timeframe: 'February 2027',
    goal: 'Refine targets and automate alerts',
    actions: 'Run 3 to 5 fifteen-minute alumni chats, set weekly LinkedIn/APS/SPIE alerts, and attend campus career fairs.',
  ),
  HiringWaveMilestone(
    timeframe: 'March – April 2027',
    goal: 'Main spring application push',
    actions: 'Submit 5 to 10 tailored applications per week to just-in-time openings and follow up on alumni referrals.',
  ),
  HiringWaveMilestone(
    timeframe: 'May – June 2027',
    goal: 'Interview, compare offers, and graduate',
    actions: 'Practice walking through 2 to 3 lab/Python projects, compare total compensation and mentorship, and wrap up offers.',
  ),
];
