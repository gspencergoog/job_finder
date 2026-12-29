/// Verified open 2027 physics listings, target employer watchlist, and the
/// 14-item Winter Break and Spring 2027 Action Plan.
///
/// Pure Dart with zero personal or university identifiers.
library;

import 'models.dart';

/// Nine verified currently open 2027 BS-physics-eligible listings spanning
/// national labs, optics/photonics, semiconductors, hardware test, fusion,
/// and commercial space on the West Coast and national research hubs.
const List<RoleEntry> open2027Roles = <RoleEntry>[
  RoleEntry(
    id: 'open-doe-suli-2027',
    track: CareerTrackId.nationalLabs,
    title: 'DOE SULI Summer 2027 Laboratory Internship',
    company: 'DOE National Labs (LBNL / LLNL / SLAC / Sandia CA / PNNL)',
    location: 'Berkeley, Livermore, Menlo Park, CA; Richland, WA',
    isWestCoast: true,
    isDefenseOrClearance: false,
    isOpenListing: true,
    applyDeadline: 'Jan 6, 2027 (5 PM ET)',
    salaryRange: r'$650/wk + housing & travel',
    workSetting: 'On-site national laboratory',
    typicalSchedule: '10-week full-time summer term',
    hiringWindow: 'Open Now (Due Jan 6, 2027)',
    keySkills: <String>[
      'Experimental Physics',
      'Python / Data Capture',
      'Lab Instrumentation',
      'Recent BS Eligible',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Apply via DOE SULI',
        url: 'https://science.osti.gov/wdts/suli',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.30,
      PreferenceAxis.researchVsProcess: 0.15,
      PreferenceAxis.startupVsEnterprise: 0.85,
      PreferenceAxis.labVsDesk: 0.20,
      PreferenceAxis.commercialVsDefense: 0.30,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'o1-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Run mentored experiments on lasers, accelerators, sensors, or detectors at a West Coast DOE lab.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.researchVsProcess,
        ],
      ),
      StatementItem(
        id: 'o1-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Analyze lab runs in Python and write a short research report and final poster with staff scientists.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 'o1-s3',
        category: StatementCategory.whyYouFit,
        text: 'Explicitly open to graduating seniors and recent BS graduates within 2 years of graduation; select two top labs in one application.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
      StatementItem(
        id: 'o1-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Tight Jan 6 deadline (including two recommendation letters), and it is a 10-week bridge rather than a permanent offer.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
    ],
  ),
  RoleEntry(
    id: 'open-nist-surf-2027',
    track: CareerTrackId.nationalLabs,
    title: 'NIST SURF Summer 2027 Research Fellowship',
    company: 'National Institute of Standards and Technology (NIST)',
    location: 'Boulder, CO or Gaithersburg, MD',
    isWestCoast: false,
    isDefenseOrClearance: false,
    isOpenListing: true,
    applyDeadline: 'Jan 26, 2027 (recs Jan 29)',
    salaryRange: r'$6,390–$7,810 + housing/travel aid',
    workSetting: 'On-site metrology & physics lab',
    typicalSchedule: '9–11 week full-time summer fellowship',
    hiringWindow: 'Open Now (Due Jan 26, 2027)',
    keySkills: <String>[
      'Precision Measurement',
      'Lab Automation',
      'Optics / Electronics',
      'Graduating Senior Eligible',
    ],
    portals: <RolePortal>[
      RolePortal(label: 'NIST SURF Program', url: 'https://www.nist.gov/surf'),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.25,
      PreferenceAxis.researchVsProcess: 0.20,
      PreferenceAxis.startupVsEnterprise: 0.85,
      PreferenceAxis.labVsDesk: 0.20,
      PreferenceAxis.commercialVsDefense: 0.15,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'o2-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Build and characterize precision measurement setups in atomic physics, quantum sensors, lasers, or RF electronics.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 'o2-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Collaborate with NIST physicists in Boulder or Gaithersburg and present at the end-of-summer symposium.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 'o2-s3',
        category: StatementCategory.whyYouFit,
        text: 'Graduating Spring 2027 seniors are explicitly eligible; includes up to \$4,500 housing and \$500 travel assistance.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.commercialVsDefense],
      ),
      StatementItem(
        id: 'o2-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Located in Boulder or Maryland rather than CA/OR/WA; check the program start date against final exams.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
    ],
  ),
  RoleEntry(
    id: 'open-nvidia-optical-test-2027',
    track: CareerTrackId.opticsPhotonics,
    title: 'Optical Package Test Engineer - New College Grad 2027',
    company: 'NVIDIA',
    location: 'Santa Clara, CA',
    isWestCoast: true,
    isDefenseOrClearance: false,
    isOpenListing: true,
    applyDeadline: 'Rolling (Open Now)',
    salaryRange: r'$82.5k–$169k/yr (Level 1 base)',
    workSetting: 'On-site optics & photonics test lab',
    typicalSchedule: 'Full-time new-grad engineering',
    hiringWindow: 'Open Now (2027 NCG)',
    keySkills: <String>[
      'BS Physics Listed',
      'Optical Test Gear',
      'Python',
      'Photonics / Lasers',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Apply at NVIDIA',
        url: 'https://nvidia.wd5.myworkdayjobs.com/NVIDIAExternalCareerSite/job/US-CA-Santa-Clara/Optical-Package-Test-Engineer---New-College-Grad-2027_JR2029525',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.25,
      PreferenceAxis.researchVsProcess: 0.55,
      PreferenceAxis.startupVsEnterprise: 0.90,
      PreferenceAxis.labVsDesk: 0.20,
      PreferenceAxis.commercialVsDefense: 0.05,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'o3-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Characterize silicon-photonics packages using lasers, optical power meters, switches, and automated Python test scripts.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 'o3-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Analyze test datasets across prototype builds to verify optical interconnect reliability and performance.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 'o3-s3',
        category: StatementCategory.whyYouFit,
        text: 'Explicitly lists a recent BS in Physics plus Python and optical lab test instrumentation in Santa Clara.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 'o3-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Highly competitive applicant pool and fast-paced Silicon Valley product milestones.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
    ],
  ),
  RoleEntry(
    id: 'open-nlight-process-i',
    track: CareerTrackId.opticsPhotonics,
    title: 'Process Engineer I (High-Power Lasers)',
    company: 'nLIGHT',
    location: 'Camas, WA (Portland metro)',
    isWestCoast: true,
    isDefenseOrClearance: false,
    isOpenListing: true,
    applyDeadline: 'Rolling (Open Now)',
    salaryRange: r'$92.5k–$100k/yr (Level I)',
    workSetting: 'On-site laser & fab engineering lab',
    typicalSchedule: 'Standard ~40 hrs/wk',
    hiringWindow: 'Open Now (Full-Time)',
    keySkills: <String>[
      'BS Physics Listed',
      'Laser / Optical Lab',
      'Process Analysis',
      'Troubleshooting',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Apply at nLIGHT',
        url: 'https://jobs.jobvite.com/nlight/job/oAReBfw0',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.25,
      PreferenceAxis.researchVsProcess: 0.65,
      PreferenceAxis.startupVsEnterprise: 0.55,
      PreferenceAxis.labVsDesk: 0.15,
      PreferenceAxis.commercialVsDefense: 0.25,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'o4-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Support semiconductor and fiber-laser process development and hardware troubleshooting on the Camas site floor.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 'o4-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Track yield, test parameters, and measurement trends with manufacturing and optical teams.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 'o4-s3',
        category: StatementCategory.whyYouFit,
        text: 'Explicitly lists a BS in Physics with transparent Process Engineer I compensation in the Portland/Vancouver corridor.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 'o4-s4',
        category: StatementCategory.honestTradeoff,
        text: 'On-site manufacturing lab environment; prefers candidates who highlight hands-on lab testing experience.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.labVsDesk],
      ),
    ],
  ),
  RoleEntry(
    id: 'open-kla-fse-ncg-2027',
    track: CareerTrackId.semiconductors,
    title: 'Semiconductor Field Service Engineer (New College Grad)',
    company: 'KLA',
    location: 'Hillsboro, OR',
    isWestCoast: true,
    isDefenseOrClearance: false,
    isOpenListing: true,
    applyDeadline: 'Rolling (Open Now)',
    salaryRange: r'$25–$42/hr + shift/OT',
    workSetting: 'On-site cleanroom & customer fabs',
    typicalSchedule: 'Fab schedule / rotating support',
    hiringWindow: 'Open Now (0 yrs exp)',
    keySkills: <String>[
      'BS + 0 Yrs Exp',
      'Optical / Wafer Inspection',
      'Hardware Debug',
      'Customer Comms',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Apply at KLA',
        url: 'https://kla.wd1.myworkdayjobs.com/Search/job/Hillsboro-OR/Semiconductor-Field-Service-Engineer---New-College-Grad_2642813-1',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.20,
      PreferenceAxis.researchVsProcess: 0.75,
      PreferenceAxis.startupVsEnterprise: 0.90,
      PreferenceAxis.labVsDesk: 0.10,
      PreferenceAxis.commercialVsDefense: 0.05,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'o5-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Install, calibrate, and diagnose optical wafer-inspection and metrology tools inside Hillsboro cleanrooms.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 'o5-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Partner with fab process teams to isolate hardware faults and document root causes.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 'o5-s3',
        category: StatementCategory.whyYouFit,
        text: 'Minimum requirement is a Bachelor degree with 0 years prior work experience; strong launchpad into chip metrology.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
      StatementItem(
        id: 'o5-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Cleanroom gowning and 24/7 customer fab support expectations including possible shift rotations.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.labVsDesk],
      ),
    ],
  ),
  RoleEntry(
    id: 'open-astranis-reliability-2027',
    track: CareerTrackId.hardwareTest,
    title: 'Electrical Reliability Associate (Summer 2027)',
    company: 'Astranis',
    location: 'San Francisco, CA',
    isWestCoast: true,
    isDefenseOrClearance: false,
    isOpenListing: true,
    applyDeadline: 'Rolling (Open Now)',
    salaryRange: r'$1,925/wk (salaried associate)',
    workSetting: 'On-site satellite hardware lab',
    typicalSchedule: '12-week summer associate (conversion path)',
    hiringWindow: 'Open Now (Summer 2027)',
    keySkills: <String>[
      'BS Physics Listed',
      'Automated Hardware Test',
      'Electronics Debug',
      'Graduating Senior Eligible',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Apply at Astranis',
        url: 'https://job-boards.greenhouse.io/astranis/jobs/4704793006',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.20,
      PreferenceAxis.researchVsProcess: 0.45,
      PreferenceAxis.startupVsEnterprise: 0.35,
      PreferenceAxis.labVsDesk: 0.15,
      PreferenceAxis.commercialVsDefense: 0.20,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'o6-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Build test benches, run stress and reliability experiments, and automate satellite electronics testing in San Francisco.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 'o6-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Debug circuit-level failures alongside electrical and RF engineers building commercial broadband satellites.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 'o6-s3',
        category: StatementCategory.whyYouFit,
        text: 'Explicitly lists a four-year degree in Physics (including graduating seniors finishing before start) and hardware test automation.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 'o6-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Fast-paced commercial space hardware culture and initial 12-week associate term before full-time conversion.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
    ],
  ),
  RoleEntry(
    id: 'open-rocketlab-avionics-test-i',
    track: CareerTrackId.hardwareTest,
    title: 'Avionics Test Engineer I',
    company: 'Rocket Lab',
    location: 'Long Beach, CA',
    isWestCoast: true,
    isDefenseOrClearance: true,
    isOpenListing: true,
    applyDeadline: 'Rolling (Open Now)',
    salaryRange: r'$68k–$93.5k/yr (base)',
    workSetting: 'On-site avionics & test lab',
    typicalSchedule: 'Full-time on-site (launch pace)',
    hiringWindow: 'Open Now (Level I)',
    keySkills: <String>[
      'Automated Test Platforms',
      'Oscilloscopes & PSUs',
      'Qualification Testing',
      'BS Technical Degree',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Apply at Rocket Lab',
        url: 'https://job-boards.greenhouse.io/rocketlab/jobs/8227130003',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.25,
      PreferenceAxis.researchVsProcess: 0.60,
      PreferenceAxis.startupVsEnterprise: 0.60,
      PreferenceAxis.labVsDesk: 0.15,
      PreferenceAxis.commercialVsDefense: 0.55,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'o7-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Develop automated test hardware and run acceptance and qualification test campaigns for spaceflight avionics.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 'o7-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Write test procedures, operate bench equipment, and triage hardware anomalies before flight.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 'o7-s3',
        category: StatementCategory.whyYouFit,
        text: 'Accepts a Bachelor degree in engineering or related technical discipline; directly uses automated lab bench skills.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 'o7-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Requires ITAR U.S. person eligibility and tighter schedule pushes around launch integration milestones.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.commercialVsDefense],
      ),
    ],
  ),
  RoleEntry(
    id: 'open-pacific-fusion-xray-2027',
    track: CareerTrackId.energyMedical,
    title: 'Summer 2027 Experimental Physics, X-Ray Diagnostics',
    company: 'Pacific Fusion',
    location: 'San Leandro, CA (East Bay)',
    isWestCoast: true,
    isDefenseOrClearance: false,
    isOpenListing: true,
    applyDeadline: 'Rolling (Open Now)',
    salaryRange: r'$30–$48/hr + $900/wk housing',
    workSetting: 'On-site fusion diagnostics lab',
    typicalSchedule: '12+ weeks starting May or June 2027',
    hiringWindow: 'Open Now (Summer 2027)',
    keySkills: <String>[
      'Experimental Physics',
      'Electronics & Diagnostics',
      'Vacuum / Lasers',
      'Lab Measurement',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Apply at Pacific Fusion',
        url: 'https://job-boards.greenhouse.io/pacificfusion/jobs/4505604009',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.15,
      PreferenceAxis.researchVsProcess: 0.20,
      PreferenceAxis.startupVsEnterprise: 0.20,
      PreferenceAxis.labVsDesk: 0.10,
      PreferenceAxis.commercialVsDefense: 0.05,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'o8-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Build, calibrate, and operate X-ray and optical diagnostics for pulsed-magnetic commercial fusion experiments.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 'o8-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Work directly with experimental physicists on vacuum systems, electronics, and shot-data analysis.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 'o8-s3',
        category: StatementCategory.whyYouFit,
        text: 'Explicitly credits hands-on lab coursework, physics clubs, and undergraduate research in electronics and measurement.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 'o8-s4',
        category: StatementCategory.honestTradeoff,
        text: '12-week summer internship format (confirm graduating-senior eligibility in your cover note) in a fast-moving fusion startup.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
    ],
  ),
  RoleEntry(
    id: 'open-relativity-thermal-2027',
    track: CareerTrackId.aerospaceDefense,
    title: 'New Grad 2027 - Thermal Engineer I',
    company: 'Relativity Space',
    location: 'Long Beach, CA',
    isWestCoast: true,
    isDefenseOrClearance: true,
    isOpenListing: true,
    applyDeadline: 'Rolling (Open Now)',
    salaryRange: r'$90k–$136k/yr (base)',
    workSetting: 'On-site hardware & test facility',
    typicalSchedule: 'Full-time new-grad engineering',
    hiringWindow: 'Open Now (Class of 2027)',
    keySkills: <String>[
      'Heat Transfer / Physics',
      'Test Instrumentation',
      'Data Processing',
      'Class of 2027',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Apply at Relativity Space',
        url: 'https://boards.greenhouse.io/relativity/jobs/8957614002?gh_jid=8957614002',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.35,
      PreferenceAxis.researchVsProcess: 0.50,
      PreferenceAxis.startupVsEnterprise: 0.45,
      PreferenceAxis.labVsDesk: 0.25,
      PreferenceAxis.commercialVsDefense: 0.55,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'o9-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Set up thermal test instrumentation, execute qualification tests, and process sensor data for launch vehicle hardware.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 'o9-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Correlate physical heat-transfer models against measured test-stand data across stage and engine tests.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 'o9-s3',
        category: StatementCategory.whyYouFit,
        text: 'Dedicated Class of 2027 opening combining physical thermal modeling, sensor instrumentation, and data correlation.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 'o9-s4',
        category: StatementCategory.honestTradeoff,
        text: 'ITAR U.S. person requirement and high-tempo launch startup hours near test milestones.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.commercialVsDefense],
      ),
    ],
  ),
];

/// Ten curated West Coast and BS-physics-friendly employers to monitor for
/// rolling winter and spring new-grad openings.
const List<TargetEmployer> targetEmployersWatchlist = <TargetEmployer>[
  TargetEmployer(
    name: 'Keysight Technologies',
    location: 'Santa Rosa, CA',
    focus: 'Test instrumentation, RF gear, and PyVISA applications engineering (watch for new-grad Applications & Test drops).',
    boardLabel: 'Keysight Jobs',
    boardUrl: 'https://jobs.keysight.com/external',
  ),
  TargetEmployer(
    name: 'Tektronix (Ralliant)',
    location: 'Beaverton, OR',
    focus: 'Oscilloscopes, hardware calibration, and automated bench validation in the Portland metro.',
    boardLabel: 'Tektronix Careers',
    boardUrl: 'https://careers.ralliant.com/tektronix/',
  ),
  TargetEmployer(
    name: 'Apple Hardware Technologies',
    location: 'Cupertino & San Diego, CA; Beaverton, OR',
    focus: 'Camera, optical sensor, and hardware validation new-grad cohorts opening in winter and spring waves.',
    boardLabel: 'Apple Careers',
    boardUrl: 'https://www.apple.com/careers/us/',
  ),
  TargetEmployer(
    name: 'Applied Materials',
    location: 'Santa Clara, CA; Hillsboro, OR',
    focus: 'New College Graduate Process Engineer and rotational Field Service Engineer cohorts.',
    boardLabel: 'Applied Materials',
    boardUrl: 'https://careers.appliedmaterials.com/careers',
  ),
  TargetEmployer(
    name: 'Lam Research',
    location: 'Fremont, CA; Tualatin, OR',
    focus: 'Early-career Field Service, Plasma/RF, and etch/deposition hardware engineering tracks.',
    boardLabel: 'Lam Research',
    boardUrl: 'https://careers.lamresearch.com/careers',
  ),
  TargetEmployer(
    name: 'ASML',
    location: 'San Diego & San Jose, CA',
    focus: 'EUV laser light sources (Cymer) and wafer metrology hardware integration and customer support.',
    boardLabel: 'ASML Careers',
    boardUrl: 'https://www.asml.com/en/careers',
  ),
  TargetEmployer(
    name: 'Coherent Corp.',
    location: 'Santa Clara, CA; Wilsonville, OR',
    focus: 'Commercial lasers, optics, and photonics test and manufacturing engineering across CA and OR.',
    boardLabel: 'Coherent Careers',
    boardUrl: 'https://www.coherent.com/company/careers',
  ),
  TargetEmployer(
    name: 'Helion Energy & Zap Energy',
    location: 'Everett, WA (Seattle metro)',
    focus: 'Commercial fusion hardware, pulsed-power electronics, and plasma diagnostics (rolling just-in-time postings).',
    boardLabel: 'Helion Careers',
    boardUrl: 'https://www.helionenergy.com/careers',
  ),
  TargetEmployer(
    name: 'Siemens Healthineers / Varian',
    location: 'Palo Alto, CA & nationwide',
    focus: 'Radiation therapy systems, medical device verification, and clinical calibration engineering.',
    boardLabel: 'Siemens Healthineers',
    boardUrl: 'https://careers.siemens-healthineers.com/global/en',
  ),
  TargetEmployer(
    name: 'LBNL, LLNL, SLAC & Sandia CA',
    location: 'Berkeley, Livermore & Menlo Park, CA',
    focus: 'Post-Baccalaureate Research Associate and entry lab technologist postings opening dynamically as grants fund.',
    boardLabel: 'LBNL Careers',
    boardUrl: 'https://jobs.lbl.gov/',
  ),
];

/// Fourteen PII-free interactive Action Plan items spanning Winter Break
/// (Dec 29, 2026) through Graduation (June 2027).
const List<ActionPlanItem> physicsActionPlanItems = <ActionPlanItem>[
  // Sprint 1: Immediate Deadlines & Alerts (Dec 29 – Jan 10)
  ActionPlanItem(
    id: 'p1-suli',
    phase: ActionPhase.sprint1Setup,
    title: 'Submit DOE SULI Summer 2027 Application',
    timeframe: 'Due Jan 6, 2027 (5 PM ET)',
    summary: 'Apply to two West Coast DOE national labs (LBNL, LLNL, SLAC, Sandia CA, or PNNL) before the Jan 6 cutoff.',
    details: <String>[
      'SULI explicitly accepts graduating seniors and recent bachelor graduates within two years of graduation.',
      'Both your application and two faculty/research recommendation letters must be submitted by Jan 6 at 5:00 PM ET.',
      'Highlight hands-on PyVISA instrument automation, nonlinear circuit modeling, and lab debugging in the research essays.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p1-suli-1',
        label: 'Create DOE WDTS account and select top two West Coast labs (e.g. LBNL and LLNL/SLAC)',
      ),
      ActionSubStep(
        id: 'p1-suli-2',
        label: 'Email two physics/research recommenders immediately with the Jan 6 (5 PM ET) deadline',
      ),
      ActionSubStep(
        id: 'p1-suli-3',
        label: 'Draft short research essays highlighting Python/PyVISA bench automation and physical modeling',
      ),
      ActionSubStep(
        id: 'p1-suli-4',
        label:
            'Upload unofficial transcript and submit before Jan 6 at 5 PM ET',
      ),
    ],
    links: <RolePortal>[
      RolePortal(
        label: 'DOE SULI Portal',
        url: 'https://science.osti.gov/wdts/suli',
      ),
    ],
    templates: <ActionCopyTemplate>[
      ActionCopyTemplate(
        title: 'Urgent SULI Recommender Email',
        body: '''Subject: Quick recommendation request for DOE SULI (Jan 6 deadline)

Dear Professor [Name],

I am applying to the DOE SULI Summer 2027 laboratory program (targeting West Coast national labs) as a graduating Physics senior, and the recommendation deadline is January 6 at 5:00 PM ET. Would you be willing to submit a short recommendation letter? I can send over my current resume, unofficial transcript, and a quick bullet list of my lab research right away so it is easy to complete.

Thank you so much for your support,
[Your Name]''',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'p1-open-apply',
    phase: ActionPhase.sprint1Setup,
    title: 'Apply to Live Open 2027 West Coast Listings',
    timeframe: 'Dec 29 – Jan 10',
    summary: 'Rate the 9 Open Now cards in the Taste tab and submit your top 3 to 5 live West Coast applications.',
    details: <String>[
      'Open the Tracks view in Taste and tap the Open Now filter to review all 9 verified live 2027 requisitions.',
      'Rolling industry requisitions at NVIDIA, nLIGHT, KLA, Astranis, Pacific Fusion, Rocket Lab, and Relativity Space close once filled.',
      'Skip pure software-engineering postings and focus on hands-on hardware test, optics, metrology, fusion, and lab roles.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p1-open-apply-1',
        label: 'Rate the 9 Open Now cards in the Taste tab to pick top matches',
      ),
      ActionSubStep(
        id: 'p1-open-apply-2',
        label: 'Apply to NVIDIA Optical Package Test NCG 2027 and nLIGHT Process Engineer I',
      ),
      ActionSubStep(
        id: 'p1-open-apply-3',
        label: 'Apply to Astranis Electrical Reliability Associate and KLA Semiconductor FSE NCG',
      ),
      ActionSubStep(
        id: 'p1-open-apply-4',
        label: 'Apply to Pacific Fusion X-Ray Diagnostics and Rocket Lab or Relativity Test I',
      ),
    ],
    links: <RolePortal>[
      RolePortal(
        label: 'NVIDIA Optical Test NCG',
        url: 'https://nvidia.wd5.myworkdayjobs.com/NVIDIAExternalCareerSite/job/US-CA-Santa-Clara/Optical-Package-Test-Engineer---New-College-Grad-2027_JR2029525',
      ),
      RolePortal(
        label: 'Astranis Reliability Associate',
        url: 'https://job-boards.greenhouse.io/astranis/jobs/4704793006',
      ),
      RolePortal(
        label: 'KLA FSE NCG (Hillsboro)',
        url: 'https://kla.wd1.myworkdayjobs.com/Search/job/Hillsboro-OR/Semiconductor-Field-Service-Engineer---New-College-Grad_2642813-1',
      ),
      RolePortal(
        label: 'Pacific Fusion X-Ray',
        url: 'https://job-boards.greenhouse.io/pacificfusion/jobs/4505604009',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'p1-alerts',
    phase: ActionPhase.sprint1Setup,
    title: 'Set Up Automated West Coast Job Alerts',
    timeframe: 'Dec 29 – Jan 10',
    summary: 'Configure weekly alerts on LinkedIn, physics boards, ChipPath, and USAJOBS so new Wave 1/2 postings come to you.',
    details: <String>[
      'Filter alerts to California, Oregon, and Washington first so your inbox stays high-signal.',
      'Exclude senior/PhD titles where possible and search for Test Engineer, Optical Engineer, Metrology, Applications Engineer, and Post-Baccalaureate.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p1-alerts-1',
        label: 'Save two LinkedIn weekly alerts (Hardware/Optical/Test and Process/Metrology/Applications) filtered to CA, OR, WA',
      ),
      ActionSubStep(
        id: 'p1-alerts-2',
        label: 'Set APS Physics Jobs and Physics Today Jobs alerts filtered to Bachelor degree + Industry/Lab',
      ),
      ActionSubStep(
        id: 'p1-alerts-3',
        label: 'Bookmark SPIE, WorkinOptics, and ChipPath (SEMI/NNME) for a 15-minute Monday scan',
      ),
      ActionSubStep(
        id: 'p1-alerts-4',
        label: 'Create a USAJOBS account with alerts for GS-1310 (Physicist) and GS-0801 (General Engineering) in CA, OR, WA',
      ),
    ],
    links: <RolePortal>[
      RolePortal(
        label: 'APS Physics Jobs',
        url: 'https://www.apsphysicsjobs.com/',
      ),
      RolePortal(
        label: 'Physics Today Jobs',
        url: 'https://jobs.physicstoday.org/',
      ),
      RolePortal(
        label: 'ChipPath Semiconductor Jobs',
        url: 'https://nnme.org/chippath/',
      ),
      RolePortal(label: 'USAJOBS', url: 'https://www.usajobs.gov/'),
    ],
  ),
  ActionPlanItem(
    id: 'p1-nist-surf',
    phase: ActionPhase.sprint1Setup,
    title: 'Submit NIST SURF Summer 2027 Application',
    timeframe: 'Due Jan 26, 2027',
    summary: 'Apply for the 9-to-11-week NIST precision-measurement fellowship (explicitly open to graduating Spring 2027 seniors).',
    details: <String>[
      'Offers \$6,390 to \$7,810 stipend plus up to \$4,500 housing and \$500 travel assistance.',
      'Boulder, CO is a premier hub for atomic physics, lasers, optics, and quantum instrumentation.',
      'Verify summer start dates against your final exam and commencement schedule before submitting.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p1-nist-surf-1',
        label: 'Verify NIST SURF Boulder/Gaithersburg summer start dates against final exams and graduation',
      ),
      ActionSubStep(
        id: 'p1-nist-surf-2',
        label: 'Confirm two recommenders can submit letters by Jan 29, 2027',
      ),
      ActionSubStep(
        id: 'p1-nist-surf-3',
        label: 'Tailor personal statement around precision instrumentation, measurement limits, and experimental physics',
      ),
      ActionSubStep(
        id: 'p1-nist-surf-4',
        label: 'Submit NIST SURF application before Jan 26, 2027 (11:59 PM ET)',
      ),
    ],
    links: <RolePortal>[
      RolePortal(label: 'NIST SURF Program', url: 'https://www.nist.gov/surf'),
    ],
  ),

  // Sprint 2: Three Tailored Resumes & Lab Portfolio (Jan 11 – Jan 25)
  ActionPlanItem(
    id: 'p2-res-test',
    phase: ActionPhase.sprint2Resumes,
    title: 'Resume A: Hardware Test, Instrumentation & Validation',
    timeframe: 'Jan 11 – Jan 15',
    summary: 'Build a 1-page resume tailored to Tektronix, Apple Validation, Astranis, Rocket Lab, and lab-bench test roles.',
    details: <String>[
      'Lead with a dense Technical Skills line: Python, PyVISA, Oscilloscopes, Function Generators, Power Supplies, LRC Circuits, Automated Test Benches.',
      'Put your automated nonlinear circuit research at the top of Experience/Projects with concrete instrumentation details.',
      'Include multi-year Physics Club officer leadership to signal ownership and teamwork.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p2-res-test-1',
        label: 'Put hardware test & PyVISA skills line right below Education',
      ),
      ActionSubStep(
        id: 'p2-res-test-2',
        label: 'Write 3 impact bullets on automated bench control, measurement-limit workarounds, and parameter estimation',
      ),
      ActionSubStep(
        id: 'p2-res-test-3',
        label:
            'Add Physics Club leadership bullets (events, projects, mentoring)',
      ),
      ActionSubStep(
        id: 'p2-res-test-4',
        label: 'Export clean 1-page PDF (LastName_Resume_HardwareTest.pdf)',
      ),
    ],
    templates: <ActionCopyTemplate>[
      ActionCopyTemplate(
        title: 'Resume A Bullet Outline (Hardware Test)',
        body: '''SKILLS: Python, PyVISA, Oscilloscopes, Programmable Function Generators & Power Supplies, LRC Circuit Debugging, Automated Data Acquisition, Error Analysis

EXPERIENCE / RESEARCH BULLETS:
- Automated voltage-sweep data collection for a nonlinear LRC circuit bench using Python and PyVISA, eliminating manual logging errors across multi-hour test runs.
- Diagnosed vendor communication bugs and worked around low-current instrument measurement limits to capture reproducible waveform data.
- Led an undergraduate Physics Club for three years (President and Vice President), coordinating technical demos, lab outreach, and peer mentoring.''',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'p2-res-optics',
    phase: ActionPhase.sprint2Resumes,
    title: 'Resume B: Optics, Semiconductors & Precision Measurement',
    timeframe: 'Jan 16 – Jan 20',
    summary: 'Build a 1-page resume tailored to NVIDIA Optical Test, nLIGHT, KLA, Applied Materials, Lam, ASML, and Coherent.',
    details: <String>[
      'Emphasize experimental characterization, statistical analysis of noisy lab measurements, curve fitting, and root-cause troubleshooting.',
      'List relevant upper-division labs (optics, electronics, modern physics, thermodynamics, statistical mechanics).',
      'Mirror keywords directly from each posting (metrology, optical power measurement, process characterization, SPC).',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p2-res-optics-1',
        label: 'Highlight optics, electronics, and experimental measurement coursework/labs',
      ),
      ActionSubStep(
        id: 'p2-res-optics-2',
        label: 'Lead research bullets with nonlinear physical modeling, parameter fitting, and noisy-data analysis',
      ),
      ActionSubStep(
        id: 'p2-res-optics-3',
        label: 'Verify clean single-column layout so Workday and Greenhouse parsers read every section cleanly',
      ),
      ActionSubStep(
        id: 'p2-res-optics-4',
        label: 'Export clean 1-page PDF (LastName_Resume_OpticsSemi.pdf)',
      ),
    ],
    templates: <ActionCopyTemplate>[
      ActionCopyTemplate(
        title: 'Resume B Bullet Outline (Optics & Semiconductors)',
        body: '''SKILLS: Experimental Characterization, Optical & Electrical Measurement, Python (NumPy, SciPy, Matplotlib), Curve Fitting, Parameter Estimation, Root-Cause Debugging

EXPERIENCE / RESEARCH BULLETS:
- Built a nonlinear Python computational model of a temperature-dependent circuit and estimated unknown physical parameters against noisy, instrument-limited lab measurements.
- Automated multi-instrument bench measurements via PyVISA to improve repeatability and throughput across experimental parameter sweeps.
- Presented experimental methodology and quantitative model-vs-data comparisons at an undergraduate research symposium.''',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'p2-res-apps',
    phase: ActionPhase.sprint2Resumes,
    title: 'Resume C: Applications, Fusion & National Labs',
    timeframe: 'Jan 21 – Jan 25',
    summary: 'Build a 1-page Applications/Fusion resume plus a 2-page federal/national-lab resume (with hours/week and GPA).',
    details: <String>[
      'Applications roles (Keysight, KLA, test vendors) prize technical communication, manual debugging, and leadership alongside bench skills.',
      'Fusion and national lab teams care about LRC/pulsed-circuit intuition, vacuum/diagnostic curiosity, and experimental rigor.',
      'For USAJOBS federal roles, keep a dedicated 2-page federal resume listing hours worked per week, month/year dates, and Physics credit hours.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p2-res-apps-1',
        label: 'Tailor 1-page Applications/Fusion version emphasizing vendor-manual debugging, presentations, and LRC circuit physics',
      ),
      ActionSubStep(
        id: 'p2-res-apps-2',
        label: 'Draft a 2-page federal/national-lab resume including hours/week, month/year dates, GPA, and Physics semester hours',
      ),
      ActionSubStep(
        id: 'p2-res-apps-3',
        label: 'Export both PDFs (LastName_Resume_Applications.pdf and LastName_Resume_Federal.pdf)',
      ),
    ],
    templates: <ActionCopyTemplate>[
      ActionCopyTemplate(
        title: 'Resume C Bullet Outline (Applications & Labs)',
        body: '''SKILLS: Customer-Ready Technical Presentations, PyVISA Instrument Control, Vendor Manual Debugging, LRC Circuit & Nonlinear Dynamics, Experimental Diagnostics, Team Leadership

EXPERIENCE / RESEARCH BULLETS:
- Resolved instrument-control protocol bugs across vendor programming manuals and documented reproducible bench procedures for future student researchers.
- Designed automated Python acquisition scripts and nonlinear physical models to characterize temperature-dependent LRC circuit behavior under low-current constraints.
- Served three years in Physics Club executive leadership, organizing events, recruiting members, and communicating complex physics topics to general audiences.''',
      ),
    ],
  ),

  // Sprint 3: References, Alumni Chats & Watchlist (Jan 26 – Feb 15)
  ActionPlanItem(
    id: 'p3-refs',
    phase: ActionPhase.sprint3Outreach,
    title: 'Lock In References & 1-Page Lab Project Sheet',
    timeframe: 'Jan 26 – Feb 2',
    summary: 'Confirm three references and prepare a clean 1-page visual summary of your automated lab project for interviews.',
    details: <String>[
      'Line up your summer research advisor, an upper-division lab professor, and one club/work supervisor.',
      'A crisp 1-page project PDF (bench block diagram + model-vs-data plot + 3 bullets) stands out in hardware interviews.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p3-refs-1',
        label: 'Confirm three references and save their exact titles, emails, and phone numbers in a reference sheet',
      ),
      ActionSubStep(
        id: 'p3-refs-2',
        label: 'Create a 1-page visual project summary (test-bench diagram, key plot, and technical takeaways)',
      ),
      ActionSubStep(
        id: 'p3-refs-3',
        label: 'Email your updated resume and target tracks to your references so they can tailor calls',
      ),
    ],
    templates: <ActionCopyTemplate>[
      ActionCopyTemplate(
        title: 'Reference Request Email',
        body: '''Subject: Reference request for entry-level physics & engineering roles (June 2027 grad)

Dear Professor [Name],

I am graduating this June and actively applying to West Coast entry-level hardware test, optics/photonics, semiconductor metrology, and national-lab roles. Would you be willing to serve as a reference for my applications? I have attached my current resume and a short list of target companies so you have full context if anyone reaches out.

Thank you for your mentorship,
[Your Name]''',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'p3-alumni',
    phase: ActionPhase.sprint3Outreach,
    title: 'Run Five 15-Minute Physics Alumni Chats',
    timeframe: 'Feb 1 – Feb 15',
    summary: 'Reach out to Physics alumni working in CA, OR, and WA hardware, optics, semiconductor, and national-lab roles.',
    details: <String>[
      'Alumni chats break ties across your 5 top tracks faster than reading 50 job descriptions and often unlock direct referrals.',
      'Ask for 15 minutes only, keep it low-pressure, and focus on what an ordinary Tuesday actually feels like.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p3-alumni-1',
        label: 'Filter your university LinkedIn Alumni page by Physics (2019–2026) in CA, OR, and WA',
      ),
      ActionSubStep(
        id: 'p3-alumni-2',
        label: 'Send 8 short outreach messages aiming for 5 confirmed 15-minute phone or video chats',
      ),
      ActionSubStep(
        id: 'p3-alumni-3',
        label: 'Ask the 4 Tuesday/skills/job-title questions and capture takeaways in your notes',
      ),
      ActionSubStep(
        id: 'p3-alumni-4',
        label: 'Send a brief thank-you message within 24 hours after each chat',
      ),
    ],
    templates: <ActionCopyTemplate>[
      ActionCopyTemplate(
        title: 'LinkedIn Alumni Outreach Message',
        body: '''Hi [Name], I'm a senior Physics major at [University] graduating in June 2027 (with summer research in Python/PyVISA automated lab measurements and Physics Club leadership). I saw your path from [University] to [Role] at [Company]. Would you have 15 minutes in the next couple of weeks for a quick call about what day-to-day work is really like and what entry-level titles to watch for with a BS? No rush at all, and thanks either way!''',
      ),
      ActionCopyTemplate(
        title: 'Four 15-Minute Alumni Chat Questions',
        body: '''1. What does an ordinary, non-exciting Tuesday look like in your job?
2. Which skills from physics labs or classes actually show up on the job?
3. What surprised you most during your first six months on the team?
4. What entry-level job titles or teams should I search if I want work similar to yours?''',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'p3-watchlist',
    phase: ActionPhase.sprint3Outreach,
    title: 'Scan Target Employers to Watch for Wave 1/2 Drops',
    timeframe: 'Bi-weekly (Jan – Apr)',
    summary: 'Check the 10 Watchlist portals in the Search tab as Q1 budgets unlock new BS-level requisitions.',
    details: <String>[
      'Companies like Keysight, Tektronix, Apple, Applied Materials, Lam Research, ASML, Coherent, Helion, Varian, and Bay Area national labs post rolling requisitions throughout winter and spring.',
      'When you spot a promising live posting, add it under Custom Posting Intake in the Search tab so you can rate and track it.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p3-watchlist-1',
        label: 'Check Keysight (Santa Rosa), Tektronix (Beaverton), and Apple Validation portals',
      ),
      ActionSubStep(
        id: 'p3-watchlist-2',
        label: 'Check Applied Materials, Lam Research, ASML, and Coherent for Spring 2027 NCG openings',
      ),
      ActionSubStep(
        id: 'p3-watchlist-3',
        label: 'Check Helion, Zap Energy, Siemens Healthineers/Varian, and LBNL/LLNL/SLAC/Sandia post-bacc boards',
      ),
    ],
    links: <RolePortal>[
      RolePortal(
        label: 'Keysight Jobs',
        url: 'https://jobs.keysight.com/external',
      ),
      RolePortal(
        label: 'Tektronix Careers',
        url: 'https://careers.ralliant.com/tektronix/',
      ),
      RolePortal(
        label: 'Applied Materials',
        url: 'https://careers.appliedmaterials.com/careers',
      ),
      RolePortal(label: 'LBNL Careers', url: 'https://jobs.lbl.gov/'),
    ],
  ),

  // Spring 2027: Just-in-Time Push & Interviews (Feb 16 – Jun 2027)
  ActionPlanItem(
    id: 'p4-career-fair',
    phase: ActionPhase.spring2027,
    title: 'Spring STEM Career Fair & Campus Recruiting',
    timeframe: 'Feb – Mar 2027',
    summary: 'Target regional West Coast hardware, optics, semiconductor, and energy booths at your spring campus fair.',
    details: <String>[
      'Review the employer roster two weeks early and print copies of Resumes A, B, and C.',
      'Prepare a 30-second pitch: BS Physics graduating June 2027, Python/PyVISA automated test bench, nonlinear physical modeling, and Physics Club leadership.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p4-career-fair-1',
        label: 'Flag top 8 West Coast engineering/lab employers on the fair roster',
      ),
      ActionSubStep(
        id: 'p4-career-fair-2',
        label: 'Practice your 30-second lab + leadership pitch aloud twice',
      ),
      ActionSubStep(
        id: 'p4-career-fair-3',
        label: 'Send LinkedIn or email follow-ups within 48 hours of the fair',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'p4-spring-push',
    phase: ActionPhase.spring2027,
    title: 'Weekly Just-in-Time Application Cadence',
    timeframe: 'Mar – Apr 2027',
    summary: 'Submit 5 to 8 tailored applications per week as mid-sized West Coast teams open June-start roles.',
    details: <String>[
      'Most mid-sized optics, hardware test, fusion, and med-tech teams hire 1 to 3 months before your June start date.',
      'Stick to your guardrails: favor West Coast commercial, science, climate, medical, and national-lab roles; skip pure SWE and defense-prime clearance roles unless a specific team excites you.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p4-spring-push-1',
        label:
            'Block two 90-minute sessions per week for targeted applications',
      ),
      ActionSubStep(
        id: 'p4-spring-push-2',
        label: 'Match each posting to Resume A, B, or C and mirror 3 to 5 key technical terms',
      ),
      ActionSubStep(
        id: 'p4-spring-push-3',
        label: 'Track promising live roles in Custom Posting Intake and share updated snapshots',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'p4-interview-prep',
    phase: ActionPhase.spring2027,
    title: 'Hardware & Lab Interview Walkthrough Prep',
    timeframe: 'Apr – May 2027',
    summary: 'Drill a 5-minute lab project walkthrough and core hardware/measurement fundamentals (no SWE LeetCode grind).',
    details: <String>[
      'Hardware test, optics, and semiconductor interviews focus on how you debug real measurements, not algorithmic whiteboarding.',
      'Be ready to sketch your nonlinear LRC bench on a whiteboard: circuit diagram, PyVISA automation loop, low-current limit workaround, and how you validated the model.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p4-interview-prep-1',
        label: 'Practice a crisp 5-minute whiteboard walkthrough of your nonlinear LRC PyVISA research project',
      ),
      ActionSubStep(
        id: 'p4-interview-prep-2',
        label: 'Review fundamentals: oscilloscope probing, RC/RLC response, noise/uncertainty propagation, and basic optics/laser safety',
      ),
      ActionSubStep(
        id: 'p4-interview-prep-3',
        label: 'Prepare 3 STAR behavioral stories (instrument bug debug, Physics Club leadership challenge, tight deadline)',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'p4-offers',
    phase: ActionPhase.spring2027,
    title: 'Compare Offers, Relocation & Mentorship',
    timeframe: 'May – Jun 2027',
    summary: 'Evaluate total compensation against local rent, ask about first-90-day mentorship, and confirm post-graduation start date.',
    details: <String>[
      'Compare base salary, sign-on/relocation bonus, equity/bonus, shift differentials, and housing costs (Bay Area/Seattle vs. Portland/Hillsboro/San Diego).',
      'Ask hiring managers what a successful first 90 days looks like and how BS physicists grow on the team.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p4-offers-1',
        label: 'Compare base pay, relocation stipend, benefits, and realistic local rent for each offer',
      ),
      ActionSubStep(
        id: 'p4-offers-2',
        label: 'Ask the hiring manager about onboarding mentorship and career ladder for BS physicists',
      ),
      ActionSubStep(
        id: 'p4-offers-3',
        label: 'Confirm start date after June 2027 graduation and politely negotiate if below posted band',
      ),
    ],
  ),
];
