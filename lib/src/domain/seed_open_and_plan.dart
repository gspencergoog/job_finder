/// Verified open 2027 physics listings (separated into Salaried Physics,
/// Summer Research Bridges, and Hourly / Engineering), target employer
/// watchlist, and the 14-item Winter Break and Spring 2027 Action Plan.
///
/// Pure Dart with zero personal or university identifiers.
library;

import 'models.dart';

/// Twelve verified currently open 2027 listings ordered with full-time
/// salaried BS-Physics roles first, followed by optional summer research
/// bridges, and clearly separated hourly or aerospace-engineering postings.
const List<RoleEntry> open2027Roles = <RoleEntry>[
  // ===========================================================================
  // Group 1: Salaried Full-Time Physics-Major Opportunities
  // ===========================================================================
  RoleEntry(
    id: 'open-lbnl-atlas-sea-2027',
    track: CareerTrackId.nationalLabs,
    title: 'Scientific Engineering Associate (Physics Division, ATLAS)',
    company: 'Lawrence Berkeley National Laboratory (LBNL)',
    location: 'Berkeley, CA',
    isWestCoast: true,
    isDefenseOrClearance: false,
    isOpenListing: true,
    listingCategory: ListingCategory.salariedPhysics,
    applyDeadline: 'Priority Jan 11, 2027 (with refs)',
    salaryRange: r'$87.6k–$92.4k/yr (salaried)',
    workSetting: 'On-site experimental physics lab',
    typicalSchedule: 'Full-time salaried (UC/LBNL benefits)',
    hiringWindow: 'Open Now (Priority Jan 11)',
    keySkills: <String>[
      'BS Physics Required',
      'Detector Electrical QC',
      'Python DAQ',
      'No Clearance Required',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'LBNL Job #7774',
        url: 'https://jobs.lbl.gov/jobs/scientific-engineering-associate-7774',
      ),
      RolePortal(
        label: 'Apply via AcademicJobsOnline',
        url: 'https://academicjobsonline.org/ajo/jobs/33690',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.25,
      PreferenceAxis.researchVsProcess: 0.20,
      PreferenceAxis.startupVsEnterprise: 0.85,
      PreferenceAxis.labVsDesk: 0.15,
      PreferenceAxis.commercialVsDefense: 0.05,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'o10-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Run electrical QC, burn-in, and thermal-cycling tests on silicon tracking detector modules for CERN LHC upgrades.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 'o10-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Operate Python/C++ DAQ benches, carry out detector R&D, and present findings at physics group meetings.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 'o10-s3',
        category: StatementCategory.whyYouFit,
        text: 'Explicitly lists a BS in Physics, salaried pay in Berkeley, open science with no security clearance, and automated bench testing.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.commercialVsDefense],
      ),
      StatementItem(
        id: 'o10-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Priority review deadline is Jan 11, 2027 (with reference letters) and prefers applicants who highlight detector/lab instrumentation.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
    ],
  ),
  RoleEntry(
    id: 'open-lbnl-atap-sea-2027',
    track: CareerTrackId.nationalLabs,
    title: 'Scientific Engineering Associate (Accelerator & Applied Physics)',
    company: 'Lawrence Berkeley National Laboratory (LBNL)',
    location: 'Berkeley, CA',
    isWestCoast: true,
    isDefenseOrClearance: false,
    isOpenListing: true,
    listingCategory: ListingCategory.salariedPhysics,
    applyDeadline: 'Rolling (Open Now)',
    salaryRange: r'$86.4k–$108k/yr (salaried)',
    workSetting: 'On-site accelerator physics lab',
    typicalSchedule: 'Full-time salaried (UC/LBNL benefits)',
    hiringWindow: 'Open Now (Full-Time)',
    keySkills: <String>[
      'BS Physics Listed',
      'Hardware-in-the-Loop',
      'Instrumentation & Controls',
      'No Clearance Required',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Apply at LBNL (#7708)',
        url: 'https://jobs.lbl.gov/jobs/scientific-engineering-associate-7708',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.35,
      PreferenceAxis.researchVsProcess: 0.20,
      PreferenceAxis.startupVsEnterprise: 0.85,
      PreferenceAxis.labVsDesk: 0.25,
      PreferenceAxis.commercialVsDefense: 0.05,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'o11-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Work in the Berkeley Accelerator Controls & Instrumentation group building physics-guided hardware-in-the-loop control setups.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.researchVsProcess,
        ],
      ),
      StatementItem(
        id: 'o11-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Test real-time feedback and data acquisition platforms alongside accelerator physicists in an open-science national lab.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.labVsDesk],
      ),
      StatementItem(
        id: 'o11-s3',
        category: StatementCategory.whyYouFit,
        text: 'Salaried full-time BS Physics role in Berkeley with zero security clearance and strong overlap with automated lab instrumentation.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.commercialVsDefense],
      ),
      StatementItem(
        id: 'o11-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Stretch role: prefers prior exposure to accelerator physics, digital signal processing, or physics-informed ML.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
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
    listingCategory: ListingCategory.salariedPhysics,
    applyDeadline: 'Rolling (Open Now)',
    salaryRange: r'$82.5k–$169k/yr (salaried base)',
    workSetting: 'On-site optics & photonics test lab',
    typicalSchedule: 'Full-time salaried new-grad',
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
    listingCategory: ListingCategory.salariedPhysics,
    applyDeadline: 'Rolling (Open Now)',
    salaryRange: r'$92.5k–$100k/yr (salaried Level I)',
    workSetting: 'On-site laser & fab engineering lab',
    typicalSchedule: 'Full-time salaried (~40 hrs/wk)',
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
        text: 'Explicitly lists a BS in Physics with transparent salaried Process Engineer I pay in the Portland/Vancouver corridor.',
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
    id: 'open-cdph-junior-health-physicist',
    track: CareerTrackId.energyMedical,
    title: 'Junior Health Physicist (CA Continuous Exam Track)',
    company: 'California Dept. of Public Health (CDPH / CalCareers)',
    location: 'Sacramento, Bay Area, or Southern California',
    isWestCoast: true,
    isDefenseOrClearance: false,
    isOpenListing: true,
    listingCategory: ListingCategory.salariedPhysics,
    applyDeadline: 'Continuous Filing (Open Now)',
    salaryRange: r'$65.6k–$86.2k/yr (salaried + pension)',
    workSetting: 'Field inspections, lab & office',
    typicalSchedule: 'Full-time salaried (~40 hrs/wk)',
    hiringWindow: 'Open Now (Seniors Eligible)',
    keySkills: <String>[
      'BS Physics Eligible',
      'Radiation Safety',
      'Detector Calibration',
      'No Clearance Required',
    ],
    portals: <RolePortal>[
      RolePortal(label: 'CalCareers Portal', url: 'https://calcareers.ca.gov/'),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.hardwareVsCode: 0.30,
      PreferenceAxis.researchVsProcess: 0.80,
      PreferenceAxis.startupVsEnterprise: 0.90,
      PreferenceAxis.labVsDesk: 0.35,
      PreferenceAxis.commercialVsDefense: 0.05,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'o12-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Inspect X-ray systems, hospitals, and radioactive material labs using radiation survey instruments and shielding calculations.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.hardwareVsCode,
          PreferenceAxis.labVsDesk,
        ],
      ),
      StatementItem(
        id: 'o12-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Evaluate compliance reports and advance toward Associate Health Physicist (\$90.7k–\$125.3k/yr) with state benefits.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
      StatementItem(
        id: 'o12-s3',
        category: StatementCategory.whyYouFit,
        text: 'Built specifically for BS Physics graduates (registered seniors can take the continuous CalCareers exam ahead of June graduation).',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.commercialVsDefense],
      ),
      StatementItem(
        id: 'o12-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Requires passing the online civil-service eligibility exam first and includes regulatory compliance documentation.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.researchVsProcess],
      ),
    ],
  ),

  // ===========================================================================
  // Group 2: Optional Summer 2027 Research Bridges (Short-Term Stipends)
  // ===========================================================================
  RoleEntry(
    id: 'open-doe-suli-2027',
    track: CareerTrackId.nationalLabs,
    title: 'DOE SULI Summer 2027 Laboratory Internship',
    company: 'DOE National Labs (LBNL / LLNL / SLAC / Sandia CA / PNNL)',
    location: 'Berkeley, Livermore, Menlo Park, CA; Richland, WA',
    isWestCoast: true,
    isDefenseOrClearance: false,
    isOpenListing: true,
    listingCategory: ListingCategory.summerBridge,
    applyDeadline: 'Jan 6, 2027 (5 PM ET)',
    salaryRange: r'$650/wk stipend + housing & travel',
    workSetting: 'On-site national laboratory',
    typicalSchedule: '10-week summer research bridge',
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
        text: 'Tight Jan 6 deadline (including two recommendation letters), and it is a 10-week stipend bridge rather than a permanent salary.',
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
    listingCategory: ListingCategory.summerBridge,
    applyDeadline: 'Jan 26, 2027 (recs Jan 29)',
    salaryRange: r'$6,390–$7,810 stipend + housing aid',
    workSetting: 'On-site metrology & physics lab',
    typicalSchedule: '9–11 week summer fellowship bridge',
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
        text: 'Short-term summer fellowship in Boulder or Maryland rather than a permanent CA/OR/WA salary; check start date vs exams.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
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
    listingCategory: ListingCategory.summerBridge,
    applyDeadline: 'Rolling (Open Now)',
    salaryRange: r'$30–$48/hr + $900/wk housing',
    workSetting: 'On-site fusion diagnostics lab',
    typicalSchedule: '12+ week summer internship',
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
        text: 'Hourly 12-week summer internship rather than permanent salaried role (confirm graduating-senior eligibility in your note).',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
    ],
  ),

  // ===========================================================================
  // Group 3: Hourly & Aerospace Engineering Options (Clearly Separated)
  // ===========================================================================
  RoleEntry(
    id: 'open-astranis-reliability-2027',
    track: CareerTrackId.hardwareTest,
    title: 'Electrical Reliability Associate (Summer 2027)',
    company: 'Astranis',
    location: 'San Francisco, CA',
    isWestCoast: true,
    isDefenseOrClearance: false,
    isOpenListing: true,
    listingCategory: ListingCategory.hourlyOrEngineering,
    applyDeadline: 'Rolling (Open Now)',
    salaryRange: r'$1,925/wk (12-week associate)',
    workSetting: 'On-site satellite hardware lab',
    typicalSchedule: '12-week associate (conversion path)',
    hiringWindow: 'Open Now (Summer 2027)',
    keySkills: <String>[
      'BS Physics Listed',
      'Automated Hardware Test',
      'EE Reliability',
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
        text: 'Engineering-focused 12-week salaried associate contract before full-time conversion in a fast-paced satellite startup.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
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
    listingCategory: ListingCategory.hourlyOrEngineering,
    applyDeadline: 'Rolling (Open Now)',
    salaryRange: r'$25–$42/hr (hourly + shift/OT)',
    workSetting: 'On-site cleanroom & customer fabs',
    typicalSchedule: 'Hourly fab schedule / rotating support',
    hiringWindow: 'Open Now (0 yrs exp)',
    keySkills: <String>[
      'BS + 0 Yrs Exp',
      'Optical / Wafer Inspection',
      'Hardware Debug',
      'Field Engineering',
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
        text: 'Minimum requirement is a Bachelor degree with 0 years prior work experience; hands-on optical metrology hardware.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.startupVsEnterprise],
      ),
      StatementItem(
        id: 'o5-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Hourly field-service engineering role with cleanroom gowning and 24/7 customer fab shift expectations.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.labVsDesk],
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
    listingCategory: ListingCategory.hourlyOrEngineering,
    applyDeadline: 'Rolling (Open Now)',
    salaryRange: r'$68k–$93.5k/yr (salaried eng)',
    workSetting: 'On-site avionics & test lab',
    typicalSchedule: 'Full-time on-site (launch pace)',
    hiringWindow: 'Open Now (Level I)',
    keySkills: <String>[
      'Automated Test Platforms',
      'Oscilloscopes & PSUs',
      'Avionics Qualification',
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
        text: 'Salaried Level I role accepting a Bachelor degree in engineering or related technical discipline.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 'o7-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Aerospace avionics engineering focus (less pure physics), ITAR eligible, and tight launch-schedule pushes.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.commercialVsDefense],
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
    listingCategory: ListingCategory.hourlyOrEngineering,
    applyDeadline: 'Rolling (Open Now)',
    salaryRange: r'$90k–$136k/yr (salaried eng)',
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
        text: 'Salaried Class of 2027 opening combining heat-transfer modeling, sensor instrumentation, and data correlation.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.hardwareVsCode],
      ),
      StatementItem(
        id: 'o9-s4',
        category: StatementCategory.honestTradeoff,
        text: 'Mechanical/aerospace thermal engineering track (ITAR required) with high-tempo launch-startup hours.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.commercialVsDefense],
      ),
    ],
  ),
];

/// Twelve curated West Coast and BS-physics-friendly employers to monitor for
/// rolling winter and spring salaried openings.
const List<TargetEmployer> targetEmployersWatchlist = <TargetEmployer>[
  TargetEmployer(
    name: 'LBNL, LLNL, SLAC & Sandia CA',
    location: 'Berkeley, Livermore & Menlo Park, CA',
    focus: 'Salaried Scientific Engineering Associate, Post-Baccalaureate Research Associate, and entry physics lab roles.',
    boardLabel: 'LBNL Careers',
    boardUrl: 'https://jobs.lbl.gov/',
  ),
  TargetEmployer(
    name: 'Oxford Instruments Asylum Research',
    location: 'Santa Barbara, CA',
    focus: 'Salaried Atomic Force Microscope (AFM) Test Engineer 1 (~77k–81k/yr) and scientific instrumentation roles hiring BS Physics grads.',
    boardLabel: 'Oxford Instruments',
    boardUrl: 'https://www.oxinst.com/careers/',
  ),
  TargetEmployer(
    name: 'Oregon Physics',
    location: 'Portland metro, OR & Menlo Park, CA',
    focus: 'Charged-particle optics, plasma physics, and electron/ion beam instruments hiring early-career BS Physics graduates.',
    boardLabel: 'Oregon Physics',
    boardUrl: 'https://www.oregon-physics.com/',
  ),
  TargetEmployer(
    name: 'Keysight Technologies',
    location: 'Santa Rosa, CA',
    focus: 'Salaried test instrumentation, RF gear, and PyVISA applications engineering roles.',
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
    focus: 'Camera, optical sensor, and hardware validation salaried new-grad cohorts opening in winter and spring waves.',
    boardLabel: 'Apple Careers',
    boardUrl: 'https://www.apple.com/careers/us/',
  ),
  TargetEmployer(
    name: 'Applied Materials',
    location: 'Santa Clara, CA; Hillsboro, OR',
    focus: 'Salaried New College Graduate Process Engineer and rotational Field Service Engineer cohorts.',
    boardLabel: 'Applied Materials',
    boardUrl: 'https://careers.appliedmaterials.com/careers',
  ),
  TargetEmployer(
    name: 'Lam Research',
    location: 'Fremont, CA; Tualatin, OR',
    focus: 'Early-career Plasma/RF, Process, and etch/deposition hardware engineering tracks.',
    boardLabel: 'Lam Research',
    boardUrl: 'https://careers.lamresearch.com/careers',
  ),
  TargetEmployer(
    name: 'ASML',
    location: 'San Diego & San Jose, CA',
    focus: 'EUV laser light sources (Cymer) and wafer metrology optical hardware integration and customer support.',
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
    focus: 'Commercial fusion hardware, pulsed-power electronics, and plasma diagnostics (rolling postings).',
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
];

/// Fourteen PII-free interactive Action Plan items spanning Winter Break
/// (Dec 29, 2026) through Graduation (June 2027), prioritizing salaried
/// BS-Physics roles first.
const List<ActionPlanItem> physicsActionPlanItems = <ActionPlanItem>[
  // Sprint 1: Immediate Salaried Deadlines & Alerts (Dec 29 – Jan 11)
  ActionPlanItem(
    id: 'p1-lbnl-atlas',
    phase: ActionPhase.sprint1Setup,
    title: 'Apply to LBNL Physics Division ATLAS Associate (Salaried)',
    timeframe: 'Priority Jan 11, 2027',
    summary: 'Full-time salaried (\$87.6k–\$92.4k/yr) BS Physics role in Berkeley testing CERN LHC silicon detectors (no clearance).',
    details: <String>[
      'Explicitly requires a BS in Physics, uses automated Python/C++ DAQ and electrical QC testing, and has zero security clearance.',
      'For full consideration, submit your application and faculty reference letters by January 11, 2027 via AcademicJobsOnline #33690.',
      'Also review LBNL Accelerator & Applied Physics (#7708, \$86.4k–\$108k/yr) if real-time instrumentation controls appeals to you.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p1-lbnl-atlas-1',
        label: 'Email two physics/research recommenders immediately for the Jan 11 priority review deadline',
      ),
      ActionSubStep(
        id: 'p1-lbnl-atlas-2',
        label: 'Tailor resume and short cover letter around PyVISA bench automation, electrical QC, and Python modeling',
      ),
      ActionSubStep(
        id: 'p1-lbnl-atlas-3',
        label: 'Submit complete application on AcademicJobsOnline (#33690) before Jan 11, 2027',
      ),
    ],
    links: <RolePortal>[
      RolePortal(
        label: 'LBNL Job #7774',
        url: 'https://jobs.lbl.gov/jobs/scientific-engineering-associate-7774',
      ),
      RolePortal(
        label: 'Apply via AcademicJobsOnline',
        url: 'https://academicjobsonline.org/ajo/jobs/33690',
      ),
      RolePortal(
        label: 'LBNL ATAP #7708',
        url: 'https://jobs.lbl.gov/jobs/scientific-engineering-associate-7708',
      ),
    ],
    templates: <ActionCopyTemplate>[
      ActionCopyTemplate(
        title: 'Recommender Email (LBNL Jan 11 / SULI Jan 6)',
        body: '''Subject: Reference letter request for LBNL Physics Associate (Jan 11 priority)

Dear Professor [Name],

I am applying for the full-time Scientific Engineering Associate role in Berkeley Lab's Physics Division (ATLAS silicon detector electrical testing), which has a priority review deadline of January 11, 2027 (and optionally DOE SULI on January 6). Would you be willing to submit a recommendation letter? I can send my updated resume, unofficial transcript, and a brief summary of my automated lab research right away.

Thank you so much for your support,
[Your Name]''',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'p1-open-apply',
    phase: ActionPhase.sprint1Setup,
    title: 'Apply to Salaried Physics Open Listings & CalCareers Exam',
    timeframe: 'Dec 29 – Jan 15',
    summary: 'Filter Tracks by Salaried Physics to apply to NVIDIA Optical Test, nLIGHT Process I, and the CalCareers Junior Health Physicist exam.',
    details: <String>[
      'Open the Tracks view in Taste and tap Salaried Physics to see permanent annual-salary roles built for BS Physics graduates first.',
      'Registered graduating seniors can take the continuous online CalCareers Junior Health Physicist exam now (\$65.6k–\$86.2k/yr) to get on the California state eligibility list before June.',
      'Hourly and aerospace-engineering roles (Astranis, KLA hourly FSE, Rocket Lab, Relativity) are separated under Open Now · Hourly / Engineering if you want backup options.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p1-open-apply-1',
        label: 'Filter Tracks by Salaried Physics and rate all 5 salaried BS-Physics listings',
      ),
      ActionSubStep(
        id: 'p1-open-apply-2',
        label: 'Submit NVIDIA Optical Package Test NCG 2027 and nLIGHT Process Engineer I',
      ),
      ActionSubStep(
        id: 'p1-open-apply-3',
        label: 'Create a CalCareers account and complete the continuous Junior Health Physicist online exam',
      ),
      ActionSubStep(
        id: 'p1-open-apply-4',
        label: 'Optionally review the separated Hourly / Engineering cards only if you want backup aerospace or field-service roles',
      ),
    ],
    links: <RolePortal>[
      RolePortal(
        label: 'NVIDIA Optical Test NCG',
        url: 'https://nvidia.wd5.myworkdayjobs.com/NVIDIAExternalCareerSite/job/US-CA-Santa-Clara/Optical-Package-Test-Engineer---New-College-Grad-2027_JR2029525',
      ),
      RolePortal(
        label: 'nLIGHT Process I',
        url: 'https://jobs.jobvite.com/nlight/job/oAReBfw0',
      ),
      RolePortal(label: 'CalCareers Portal', url: 'https://calcareers.ca.gov/'),
    ],
  ),
  ActionPlanItem(
    id: 'p1-suli',
    phase: ActionPhase.sprint1Setup,
    title: 'Optional Summer Bridges: DOE SULI (Jan 6) & NIST SURF (Jan 26)',
    timeframe: 'Due Jan 6 & Jan 26',
    summary: 'Only if you want a paid 10-week national-lab summer research bridge alongside permanent salaried applications.',
    details: <String>[
      'Both DOE SULI (West Coast DOE labs, due Jan 6 at 5 PM ET) and NIST SURF (Boulder CO / Gaithersburg MD, due Jan 26) accept graduating BS Physics seniors.',
      'These pay short-term stipends plus housing/travel rather than permanent annual salaries, so prioritize permanent roles like LBNL #7774 if time is tight.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p1-suli-1',
        label: 'Decide whether to apply for a summer research bridge in addition to permanent salaried jobs',
      ),
      ActionSubStep(
        id: 'p1-suli-2',
        label: 'If applying to DOE SULI, submit application + 2 letters by Jan 6 at 5:00 PM ET',
      ),
      ActionSubStep(
        id: 'p1-suli-3',
        label: 'If applying to NIST SURF, verify Boulder start dates vs exams and submit by Jan 26 (letters Jan 29)',
      ),
    ],
    links: <RolePortal>[
      RolePortal(
        label: 'DOE SULI Portal',
        url: 'https://science.osti.gov/wdts/suli',
      ),
      RolePortal(label: 'NIST SURF Program', url: 'https://www.nist.gov/surf'),
    ],
  ),
  ActionPlanItem(
    id: 'p1-alerts',
    phase: ActionPhase.sprint1Setup,
    title: 'Set Up Automated West Coast Physics Job Alerts',
    timeframe: 'Dec 29 – Jan 11',
    summary: 'Configure weekly alerts on AcademicJobsOnline, APS/Physics Today, LinkedIn, CalCareers, and USAJOBS.',
    details: <String>[
      'Filter alerts to California, Oregon, and Washington first so your inbox stays high-signal.',
      'Include physics-major titles alongside industry titles: Scientific Engineering Associate, Staff Research Associate, Health Physicist, Radiation Safety Specialist, Optical/Laser Engineer I, and Metrology.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p1-alerts-1',
        label: 'Bookmark AcademicJobsOnline and LBNL/SLAC boards for salaried Physics Division & SRA postings',
      ),
      ActionSubStep(
        id: 'p1-alerts-2',
        label: 'Set APS Physics Jobs and Physics Today Jobs alerts filtered to Bachelor degree + Industry/Lab',
      ),
      ActionSubStep(
        id: 'p1-alerts-3',
        label: 'Save weekly LinkedIn alerts (Optical/Test/Metrology and Health Physics/Data Analyst) in CA, OR, WA',
      ),
      ActionSubStep(
        id: 'p1-alerts-4',
        label: 'Set USAJOBS alerts for GS-1306 (Health Physicist) and GS-1310 (Physicist) in CA, OR, WA',
      ),
    ],
    links: <RolePortal>[
      RolePortal(
        label: 'AcademicJobsOnline',
        url: 'https://academicjobsonline.org/',
      ),
      RolePortal(
        label: 'APS Physics Jobs',
        url: 'https://www.apsphysicsjobs.com/',
      ),
      RolePortal(
        label: 'Physics Today Jobs',
        url: 'https://jobs.physicstoday.org/',
      ),
      RolePortal(label: 'USAJOBS', url: 'https://www.usajobs.gov/'),
    ],
  ),

  // Sprint 2: Three Tailored Resumes & Lab Portfolio (Jan 12 – Jan 25)
  ActionPlanItem(
    id: 'p2-res-test',
    phase: ActionPhase.sprint2Resumes,
    title: 'Resume A: Experimental Physics, National Labs & Detectors',
    timeframe: 'Jan 12 – Jan 15',
    summary: 'Build a 1-page resume tailored to LBNL Scientific Engineering Associate, UC Staff Research Associate, and instrument makers.',
    details: <String>[
      'Lead with a dense Lab & Measurement Skills line: Python, PyVISA, Automated DAQ, Oscilloscopes, Function Generators, Power Supplies, Nonlinear Parameter Estimation.',
      'Put your automated nonlinear circuit research at the top of Experience/Projects with concrete measurement-limit workarounds.',
      'Include multi-year Physics Club officer leadership to signal ownership and teamwork.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p2-res-test-1',
        label: 'Put experimental physics & PyVISA skills line right below Education',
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
        label:
            'Export clean 1-page PDF (LastName_Resume_ExperimentalPhysics.pdf)',
      ),
    ],
    templates: <ActionCopyTemplate>[
      ActionCopyTemplate(
        title: 'Resume A Bullet Outline (Experimental Physics & Labs)',
        body: '''SKILLS: Experimental Physics, Python, PyVISA, Automated Data Acquisition (DAQ), Oscilloscopes, Programmable Function Generators & Power Supplies, Series LRC Circuits, Uncertainty Analysis

EXPERIENCE / RESEARCH BULLETS:
- Automated multi-hour voltage-sweep data collection for a nonlinear LRC circuit bench using Python and PyVISA, eliminating manual logging errors across experimental runs.
- Diagnosed instrument communication bugs and engineered a workaround for low-current equipment limits to capture reproducible waveform data.
- Led an undergraduate Physics Club for three years (President and Vice President), coordinating technical demos, lab outreach, and peer mentoring.''',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'p2-res-optics',
    phase: ActionPhase.sprint2Resumes,
    title: 'Resume B: Optics, Lasers & Precision Measurement',
    timeframe: 'Jan 16 – Jan 20',
    summary: 'Build a 1-page resume tailored to NVIDIA Optical Test, nLIGHT, Oxford Instruments, Oregon Physics, Coherent, and ASML.',
    details: <String>[
      'Emphasize experimental characterization, statistical analysis of noisy lab measurements, curve fitting, and root-cause troubleshooting.',
      'List relevant upper-division labs (optics, electronics, modern physics, thermodynamics, statistical mechanics).',
      'Mirror keywords directly from each posting (optical power measurement, laser characterization, metrology, SPC).',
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
        label: 'Export clean 1-page PDF (LastName_Resume_OpticsMetrology.pdf)',
      ),
    ],
    templates: <ActionCopyTemplate>[
      ActionCopyTemplate(
        title: 'Resume B Bullet Outline (Optics & Precision Measurement)',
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
    title: 'Resume C: Health Physics, Applications & Quantitative Analysis',
    timeframe: 'Jan 21 – Jan 25',
    summary: 'Build a 1-page Applications/Health Physics/Analyst resume plus a 2-page state/federal version (with hours/week and Physics units).',
    details: <String>[
      'Health Physics (CDPH, UC Health, USAJOBS GS-1306) checks explicit semester hours in physics, calculus, modern/nuclear physics, and lab safety.',
      'Applications roles (Keysight, Oxford Instruments) prize vendor-manual debugging, technical presentations, and club leadership.',
      'Keep a dedicated 2-page federal/state resume listing hours worked per week, month/year dates, GPA, and total Physics semester credit hours.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p2-res-apps-1',
        label: 'Tailor 1-page Applications / Health Physics / Quantitative Analyst version emphasizing calibration, presentations, and data analysis',
      ),
      ActionSubStep(
        id: 'p2-res-apps-2',
        label: 'Draft a 2-page state/federal resume including hours/week, month/year dates, GPA, and Physics semester hours',
      ),
      ActionSubStep(
        id: 'p2-res-apps-3',
        label: 'Export both PDFs (LastName_Resume_HealthApps.pdf and LastName_Resume_GovLab.pdf)',
      ),
    ],
    templates: <ActionCopyTemplate>[
      ActionCopyTemplate(
        title: 'Resume C Bullet Outline (Health Physics & Applications)',
        body: '''SKILLS: Calibration & Measurement Compliance, Technical Presentations, PyVISA Instrument Control, Vendor Manual Debugging, Statistical Error Analysis, Python Data Analysis, Team Leadership

EXPERIENCE / RESEARCH BULLETS:
- Resolved instrument-control protocol bugs across vendor manuals and documented reproducible calibration and measurement procedures for lab teams.
- Designed automated Python analysis scripts and nonlinear physical models to quantify noisy lab measurements under strict instrument limits.
- Served three years in Physics Club executive leadership, organizing events, mentoring peers, and explaining technical physics concepts clearly.''',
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
      'A crisp 1-page project PDF (bench block diagram + model-vs-data plot + 3 bullets) stands out in national-lab and instrumentation interviews.',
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
        body: '''Subject: Reference request for entry-level physics roles (June 2027 grad)

Dear Professor [Name],

I am graduating this June and applying to salaried West Coast roles for physics majors across national labs, optics/photonics, scientific instrumentation, and health physics. Would you be willing to serve as a reference for my applications? I have attached my current resume and a short list of target employers so you have context if anyone contacts you.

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
    summary: 'Reach out to Physics alumni working in CA, OR, and WA national labs, optics, health physics, and instrumentation roles.',
    details: <String>[
      'Alumni chats reveal which salaried roles actually hire BS Physics grads without an engineering degree and often unlock direct referrals.',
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
        body: '''Hi [Name], I'm a senior Physics major at [University] graduating in June 2027 (with summer research in Python/PyVISA automated lab measurements and Physics Club leadership). I saw your path from [University] to [Role] at [Company]. Would you have 15 minutes in the next couple of weeks for a quick call about what day-to-day work is really like and what salaried entry-level titles to watch for with a BS in Physics? No rush at all, and thanks either way!''',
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
    title: 'Scan Physics-First Target Employers & UC Lab Boards',
    timeframe: 'Bi-weekly (Jan – Apr)',
    summary: 'Check the 12 Watchlist portals in Search plus UC/Stanford/UW Staff Research Associate and Radiation Safety boards.',
    details: <String>[
      'Salaried Staff Research Associate (SRA I/II), Health Physicist, and physics-first instrument roles (Oxford Instruments, Oregon Physics, Keysight, Tektronix, Coherent, LBNL/SLAC) post rolling requisitions from February through May.',
      'Log promising live postings under Custom Posting Intake in the Search tab to track impressions and share updates.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p3-watchlist-1',
        label: 'Check LBNL, SLAC, AcademicJobsOnline, and UC Staff Research Associate boards',
      ),
      ActionSubStep(
        id: 'p3-watchlist-2',
        label: 'Check Oxford Instruments (Santa Barbara), Oregon Physics, Keysight (Santa Rosa), and Tektronix (Beaverton)',
      ),
      ActionSubStep(
        id: 'p3-watchlist-3',
        label: 'Check CalCareers (CDPH Health Physicist vacancies), Coherent, Applied Materials, ASML, and Siemens Healthineers/Varian',
      ),
    ],
    links: <RolePortal>[
      RolePortal(label: 'LBNL Careers', url: 'https://jobs.lbl.gov/'),
      RolePortal(
        label: 'Oxford Instruments',
        url: 'https://www.oxinst.com/careers/',
      ),
      RolePortal(
        label: 'Oregon Physics',
        url: 'https://www.oregon-physics.com/',
      ),
      RolePortal(
        label: 'Keysight Jobs',
        url: 'https://jobs.keysight.com/external',
      ),
    ],
  ),

  // Spring 2027: Just-in-Time Push & Interviews (Feb 16 – Jun 2027)
  ActionPlanItem(
    id: 'p4-career-fair',
    phase: ActionPhase.spring2027,
    title: 'Spring STEM Career Fair & Campus Recruiting',
    timeframe: 'Feb – Mar 2027',
    summary: 'Target regional West Coast national labs, instrumentation, optics, health-physics, and energy booths at your spring campus fair.',
    details: <String>[
      'Review the employer roster two weeks early and print copies of Resumes A, B, and C.',
      'Prepare a 30-second pitch: BS Physics graduating June 2027, Python/PyVISA automated test bench, nonlinear physical modeling, and Physics Club leadership.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p4-career-fair-1',
        label: 'Flag top 8 West Coast lab, optics, and science employers on the fair roster',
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
    summary: 'Submit 5 to 8 tailored applications per week as salaried June-start lab, optics, health physics, and analyst roles open.',
    details: <String>[
      'Most UC/national-lab SRA roles, scientific instrument makers, and state/hospital health-physics teams hire 1 to 3 months before June start dates.',
      'Stick to your guardrails: favor salaried West Coast commercial, lab, science, climate, medical, and data-analyst roles; skip pure SWE and defense primes.',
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
    title: 'Physics & Lab Interview Walkthrough Prep',
    timeframe: 'Apr – May 2027',
    summary: 'Drill a 5-minute lab project walkthrough and core measurement/physics fundamentals (no SWE LeetCode grind).',
    details: <String>[
      'National-lab, optics, instrumentation, and health-physics interviews focus on how you design, debug, and interpret real measurements.',
      'Be ready to sketch your nonlinear LRC bench on a whiteboard: circuit diagram, PyVISA automation loop, low-current limit workaround, and parameter estimation.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p4-interview-prep-1',
        label: 'Practice a crisp 5-minute whiteboard walkthrough of your nonlinear LRC PyVISA research project',
      ),
      ActionSubStep(
        id: 'p4-interview-prep-2',
        label: 'Review fundamentals: oscilloscope probing, RC/RLC response, uncertainty propagation, optics/laser safety, and basic radiation concepts',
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
    summary: 'Evaluate annual base salary, retirement/benefits, relocation support, local West Coast rent, and first-90-day mentorship.',
    details: <String>[
      'Compare base salary, pension/401k match, relocation stipend, and realistic local rent (Bay Area/Seattle vs. Portland/Sacramento/Santa Barbara/San Diego).',
      'Ask hiring managers what a successful first 90 days looks like and how BS physicists grow on the team.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'p4-offers-1',
        label: 'Compare annual salary, benefits, relocation stipend, and realistic local rent for each offer',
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
