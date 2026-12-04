/**
 * Extracts verified portfolio data from the Google Sheet
 * (`1dVl5rZdviYcPH0M6k3Uk9LsYuFdzP2EPFRX8m31rtiA`) and seeds missing
 * Firestore documents on project `task-192a1` without overwriting existing
 * customized records or inventing missing entries.
 *
 * Usage:
 *   cd scripts
 *   node seed_from_sheet.js
 */
const fs = require('fs');
const path = require('path');
const https = require('https');
const admin = require('firebase-admin');

const SPREADSHEET_ID = '1dVl5rZdviYcPH0M6k3Uk9LsYuFdzP2EPFRX8m31rtiA';
const keyPath = path.join(__dirname, 'serviceAccountKey.json');

if (!fs.existsSync(keyPath)) {
  console.error('❌ Missing scripts/serviceAccountKey.json');
  process.exit(1);
}

admin.initializeApp({
  credential: admin.credential.cert(require(keyPath)),
  projectId: 'task-192a1',
});

const db = admin.firestore();
const serverTimestamp = admin.firestore.FieldValue.serverTimestamp;

function fetchGviz(sheetName) {
  const url = `https://docs.google.com/spreadsheets/d/${SPREADSHEET_ID}/gviz/tq?tqx=out:json&sheet=${encodeURIComponent(
    sheetName
  )}`;
  return new Promise((resolve, reject) => {
    https
      .get(url, (res) => {
        let body = '';
        res.on('data', (chunk) => (body += chunk));
        res.on('end', () => {
          const match = body.match(/setResponse\(([\s\S]*)\);\s*$/);
          if (!match) return resolve({ cols: [], rows: [] });
          try {
            const parsed = JSON.parse(match[1]);
            resolve(parsed.table || { cols: [], rows: [] });
          } catch (e) {
            reject(e);
          }
        });
      })
      .on('error', reject);
  });
}

function cellVal(row, idx) {
  const cell = row?.c?.[idx];
  if (!cell) return '';
  if (cell.f !== undefined && cell.f !== null) return String(cell.f).trim();
  if (cell.v !== undefined && cell.v !== null) return String(cell.v).trim();
  return '';
}

function emptyFileRef() {
  return {
    downloadUrl: '',
    storagePath: '',
    fileName: '',
    contentType: '',
    fileSize: 0,
  };
}

async function run() {
  const [myDataTable, socialTable, projectsTable, skillsTable] =
    await Promise.all([
      fetchGviz('mydata'),
      fetchGviz('social_links'),
      fetchGviz('my project list'),
      fetchGviz('Skills'),
    ]);

  // 1. Parse `mydata` row
  const myRow = myDataTable.rows?.[0];
  const phoneNumber = cellVal(myRow, 0) || '9207564536';
  const emailAddress = cellVal(myRow, 1) || 'sadiqli46221@gmail.com';
  const resumeUrl =
    cellVal(myRow, 3) ||
    'https://github.com/sadiqali4536/my-portfolio/raw/main/Desktop/SADIQALI_Flutter_BSc%C2%A0CS.pdf';

  // 2. Parse `social_links`
  const sheetSocialMap = {};
  for (const r of socialTable.rows || []) {
    const key = cellVal(r, 0).toLowerCase();
    const val = cellVal(r, 1);
    if (key && val && key !== 'key' && val.startsWith('http')) {
      sheetSocialMap[key] = val;
    }
  }

  let createdCount = 0;

  // portfolio/main
  const portfolioRef = db.collection('portfolio').doc('main');
  if (!(await portfolioRef.get()).exists) {
    await portfolioRef.set({
      fullName: 'Sadiqali N.M',
      designation: 'Flutter Developer',
      professionalTitle: 'Flutter Developer | Mobile Application Developer',
      heroHeadline: 'Building Powerful Mobile Experiences with Flutter.',
      heroSubtitle:
        'Flutter Developer specializing in Android and iOS application development.',
      aboutBiography:
        "I'm Sadiqali N.M, a Flutter Developer with 1.6 years of professional experience building and maintaining cross-platform mobile applications for Android and iOS. I have contributed to 65+ mobile application projects, working with Flutter, Dart, REST APIs, Firebase, GetX, BLoC, and third-party integrations. I focus on developing reliable, scalable, and user-friendly mobile applications.",
      focusStatement:
        '"Flutter Developer | Mobile Application Developer focused on building reliable, scalable, and user-friendly mobile applications."',
      experienceYears: '1.6',
      location: 'India',
      emailAddress,
      phoneNumber,
      resumeUrl,
      profileImage: emptyFileRef(),
      resumeFile: emptyFileRef(),
      fallbackProfileAsset: 'assets/images/Sadiq_Ali_Business_Profile.png',
      isVisible: true,
      updatedAt: serverTimestamp(),
    });
    createdCount++;
    console.log('Seeded portfolio/main');
  }

  // settings/general
  const settingsRef = db.collection('settings').doc('general');
  if (!(await settingsRef.get()).exists) {
    await settingsRef.set({
      footerTagline:
        'Flutter Developer | Building Cross-Platform Mobile Applications',
      footerDescription: '',
      copyrightText: '© 2026 Sadiqali N.M All Rights Reserved.',
      copyrightYear: '2026',
      additionalLinks: [],
      showSocialLinks: true,
      isVisible: true,
      updatedAt: serverTimestamp(),
    });
    createdCount++;
    console.log('Seeded settings/general');
  }

  // social_links
  if ((await db.collection('social_links').limit(1).get()).empty) {
    const defaults = [
      {
        id: 'social_github',
        platform: 'github',
        label: 'GitHub',
        url: sheetSocialMap.github || 'https://github.com/sadiqali4536/',
        iconKey: 'github',
        assetPath: 'assets/images/GitHub.png',
        sortOrder: 1,
      },
      {
        id: 'social_linkedin',
        platform: 'linkedin',
        label: 'LinkedIn',
        url:
          sheetSocialMap.linkedin ||
          'https://www.linkedin.com/in/sadiqali-nm-86aa68315/',
        iconKey: 'linkedin',
        assetPath: 'assets/images/linkdin_icon.png',
        sortOrder: 2,
      },
      {
        id: 'social_instagram',
        platform: 'instagram',
        label: 'Instagram',
        url:
          sheetSocialMap.instagram || 'https://www.instagram.com/__saaadiq__/',
        iconKey: 'instagram',
        assetPath: 'assets/images/instagram_icon.png',
        sortOrder: 3,
      },
      {
        id: 'social_whatsapp',
        platform: 'whatsapp',
        label: 'WhatsApp',
        url:
          sheetSocialMap.whatsapp ||
          'https://api.whatsapp.com/send?phone=919207564536&text=&app_absent=0',
        iconKey: 'whatsapp',
        assetPath: 'assets/images/whatsapp.png',
        sortOrder: 4,
      },
    ];
    for (const item of defaults) {
      await db
        .collection('social_links')
        .doc(item.id)
        .set({
          ...item,
          isVisible: true,
          createdAt: serverTimestamp(),
          updatedAt: serverTimestamp(),
        });
      createdCount++;
    }
    console.log(`Seeded ${defaults.length} social_links`);
  }

  // highlights
  if ((await db.collection('highlights').limit(1).get()).empty) {
    const highlights = [
      {
        id: 'highlight_apps',
        title: 'Mobile App Contributions',
        value: '65+',
        description: 'Contributed to 65+ mobile application projects',
        iconKey: 'apps',
        colorHex: 0xffffc107,
        sortOrder: 1,
      },
      {
        id: 'highlight_exp',
        title: 'Professional Experience',
        value: '1.6 yrs',
        description: '1.6 years of professional Flutter & Dart experience',
        iconKey: 'work',
        colorHex: 0xff2196f3,
        sortOrder: 2,
      },
      {
        id: 'highlight_platforms',
        title: 'Cross-Platform Focus',
        value: 'Android & iOS',
        description: 'Android and iOS development, deployment and maintenance',
        iconKey: 'devices',
        colorHex: 0xff4caf50,
        sortOrder: 3,
      },
    ];
    for (const h of highlights) {
      await db
        .collection('highlights')
        .doc(h.id)
        .set({
          ...h,
          isVisible: true,
          createdAt: serverTimestamp(),
          updatedAt: serverTimestamp(),
        });
      createdCount++;
    }
    console.log(`Seeded ${highlights.length} highlights`);
  }

  // skills (combine any valid rows in Google Sheet + verified default catalog)
  if ((await db.collection('skills').limit(1).get()).empty) {
    const skills = [
      ['skill_flutter', 'Flutter', 'Framework', 'flutter', 'assets/images/flutter-logo.png'],
      ['skill_dart', 'Dart', 'Language', 'dart', 'assets/images/Dart.png'],
      ['skill_getx', 'GetX', 'State Management', 'getx', ''],
      ['skill_bloc', 'BLoC', 'State Management', 'bloc', 'assets/images/bloc.png'],
      ['skill_rest_api', 'REST API Integration', 'Backend & APIs', 'rest api integration', 'assets/images/Api.png'],
      ['skill_firebase', 'Firebase', 'Backend & APIs', 'firebase', 'assets/images/Firebase.png'],
      ['skill_razorpay', 'Razorpay', 'Integrations', 'razorpay', ''],
      ['skill_zoom', 'Zoom SDK', 'Integrations', 'zoom sdk', ''],
      ['skill_vimeo', 'Vimeo Integration', 'Integrations', 'vimeo integration', ''],
      ['skill_git', 'Git', 'Tools', 'git', 'assets/images/Git_icon.png'],
      ['skill_github', 'GitHub', 'Tools', 'github', 'assets/images/GitHub.png'],
      ['skill_android', 'Android', 'Platforms', 'android', ''],
      ['skill_ios', 'iOS', 'Platforms', 'ios', ''],
      ['skill_push', 'Push Notifications', 'Integrations', 'push notifications', ''],
      ['skill_play_store', 'Play Store Deployment', 'Deployment', 'play store deployment', ''],
      ['skill_app_store', 'App Store Deployment', 'Deployment', 'app store deployment', ''],
    ];
    let order = 1;
    for (const [id, name, category, iconKey, assetPath] of skills) {
      await db
        .collection('skills')
        .doc(id)
        .set({
          name,
          category,
          iconKey,
          iconFile: emptyFileRef(),
          assetPath,
          sortOrder: order++,
          isVisible: true,
          createdAt: serverTimestamp(),
          updatedAt: serverTimestamp(),
        });
      createdCount++;
    }

    for (const r of skillsTable.rows || []) {
      const img = cellVal(r, 0);
      const title = cellVal(r, 1);
      if (title && title.toLowerCase() !== 'title') {
        await db.collection('skills').add({
          name: title,
          category: 'General',
          iconKey: title.toLowerCase(),
          iconFile: img.startsWith('http')
            ? { ...emptyFileRef(), downloadUrl: img }
            : emptyFileRef(),
          assetPath: '',
          sortOrder: order++,
          isVisible: true,
          createdAt: serverTimestamp(),
          updatedAt: serverTimestamp(),
        });
        createdCount++;
      }
    }
    console.log(`Seeded ${order - 1} skills`);
  }

  // services
  if ((await db.collection('services').limit(1).get()).empty) {
    const services = [
      {
        id: 'service_mobile',
        title: 'Mobile App Development',
        shortDescription: 'Flutter — iOS & Android cross-platform solutions',
        iconKey: 'phone_android',
        bgColorHex: 0xffe8f3ff,
        iconColorHex: 0xff007bff,
        features: [
          'Cross-platform development with Flutter',
          'Native iOS and Android app development',
          'App Store and Google Play deployment',
          'Push notifications integration',
          'Offline functionality and data sync',
          'Payment gateway integration',
          'Social media authentication',
          'Real-time updates and messaging',
        ],
      },
      {
        id: 'service_web',
        title: 'Web App Development',
        shortDescription: 'Flutter Web, Node.js, Firebase integration',
        iconKey: 'web',
        bgColorHex: 0xffe9f9f0,
        iconColorHex: 0xff00c853,
        features: [
          'Responsive web applications',
          'Progressive Web Apps (PWA)',
          'Single Page Applications (SPA)',
          'Server-side rendering (SSR)',
          'Firebase and cloud integration',
          'RESTful API development',
          'Database design and optimization',
          'SEO optimization',
        ],
      },
      {
        id: 'service_desktop',
        title: 'Desktop Applications',
        shortDescription: 'Windows, macOS, Linux native apps',
        iconKey: 'desktop_mac_outlined',
        bgColorHex: 0xfff3e8ff,
        iconColorHex: 0xff8e24aa,
        features: [
          'Cross-platform desktop apps',
          'Windows native applications',
          'macOS native applications',
          'Linux compatible software',
          'System tray integration',
          'File system operations',
          'Hardware integration',
          'Auto-update functionality',
        ],
      },
      {
        id: 'service_uiux',
        title: 'UI/UX Design',
        shortDescription: 'Modern, user-centered design solutions',
        iconKey: 'brush',
        bgColorHex: 0xfffff3e0,
        iconColorHex: 0xffff9800,
        features: [
          'User research and analysis',
          'Wireframing and prototyping',
          'Interactive mockups',
          'Design system creation',
          'Responsive design',
          'Accessibility compliance',
          'Usability testing',
          'Brand identity design',
        ],
      },
      {
        id: 'service_api',
        title: 'API & Backend',
        shortDescription: 'FastAPI, Firebase, REST API integration',
        iconKey: 'cloud',
        bgColorHex: 0xffe3f2fd,
        iconColorHex: 0xff2196f3,
        features: [
          'RESTful API development',
          'GraphQL API implementation',
          'Firebase backend services',
          'Database architecture',
          'Authentication and authorization',
          'API documentation',
          'Performance optimization',
          'Cloud deployment (AWS, GCP, Azure)',
        ],
      },
      {
        id: 'service_custom',
        title: 'Custom Solutions',
        shortDescription: 'Tailored business software development',
        iconKey: 'settings_suggest',
        bgColorHex: 0xffe8f5e9,
        iconColorHex: 0xff4caf50,
        features: [
          'Custom business applications',
          'Enterprise software solutions',
          'Legacy system modernization',
          'Third-party integrations',
          'Workflow automation',
          'Data migration services',
          'Consulting and strategy',
          'Ongoing maintenance and support',
        ],
      },
    ];
    let order = 1;
    for (const s of services) {
      await db
        .collection('services')
        .doc(s.id)
        .set({
          ...s,
          fullDescription: s.shortDescription,
          description: s.shortDescription,
          iconFile: emptyFileRef(),
          sortOrder: order++,
          isVisible: true,
          createdAt: serverTimestamp(),
          updatedAt: serverTimestamp(),
        });
      createdCount++;
    }
    console.log(`Seeded ${services.length} services`);
  }

  // clients
  if ((await db.collection('clients').limit(1).get()).empty) {
    const clients = [
      ['client_career_maker', 'Career Maker', 'assets/client_logs/CAREER_MAKER.png'],
      ['client_edbebo', 'EDBEBO', 'assets/client_logs/EDBEBO.png'],
      ['client_eduthalim', 'Eduthalim', 'assets/client_logs/EDUTHALIM.png'],
      ['client_expertz360', 'EXPERTZ 360', 'assets/client_logs/EXPERTZ360.png'],
      ['client_finzcom', 'FINZCOM', 'assets/client_logs/FINZCOM.png'],
      ['client_gec', 'Global Education campus', 'assets/client_logs/GEC.png'],
      ['client_grace', 'grace', 'assets/client_logs/GRACE.png'],
      ['client_grow_lern', 'GROW LERN', 'assets/client_logs/GROW_LERN.png'],
      ['client_my_exam_winner', 'MY EXAM WINNER', 'assets/client_logs/MY_EXAM_WINNER.png'],
      ['client_parambadan', 'PARAMBADAN', 'assets/client_logs/PARAMBADAN.png'],
      ['client_phoenix', 'PHOENIX', 'assets/client_logs/PHOENIX.png'],
      ['client_plus_point', 'PLUS POINT', 'assets/client_logs/PLUS_POINT.png'],
      ['client_renewed', 'RENEWED', 'assets/client_logs/RENEWED.png'],
      ['client_skil_versity', 'SKIL VERSITY', 'assets/client_logs/SKIL_VERSITY.png'],
      ['client_skillage', 'SKILLAGE', 'assets/client_logs/SKILLAGE.png'],
      ['client_skyil', 'SKYIL', 'assets/client_logs/SKYIL.png'],
      ['client_teachers_academy', 'TECHERS ACADEMY', 'assets/client_logs/TECHERS_ACADEMY.png'],
      ['client_tuitonline', 'TUITONLINE', 'assets/client_logs/TUITONLINE.png'],
      ['client_upgrade_psc', 'UPGRADE PSC', 'assets/client_logs/UPGRADE_PSC.png'],
    ];
    let order = 1;
    for (const [id, name, assetPath] of clients) {
      await db
        .collection('clients')
        .doc(id)
        .set({
          name,
          logoFile: emptyFileRef(),
          assetPath,
          websiteUrl: '',
          description: '',
          sortOrder: order++,
          isVisible: true,
          createdAt: serverTimestamp(),
          updatedAt: serverTimestamp(),
        });
      createdCount++;
    }
    console.log(`Seeded ${clients.length} clients`);
  }

  // projects from Google Sheet (only if valid title + description rows exist)
  if ((await db.collection('projects').limit(1).get()).empty) {
    let order = 1;
    for (const r of projectsTable.rows || []) {
      const title = cellVal(r, 0);
      const description = cellVal(r, 1);
      const image = cellVal(r, 2);
      const tech = cellVal(r, 3);
      const features = cellVal(r, 4);
      const gallery = cellVal(r, 5);
      if (!title || title.toLowerCase() === 'title' || (!description && !image)) {
        continue;
      }
      await db.collection('projects').add({
        title,
        shortDescription: description,
        fullDescription: description,
        description,
        category: 'Mobile App',
        coverImage: image.startsWith('http')
          ? { ...emptyFileRef(), downloadUrl: image }
          : emptyFileRef(),
        technologies: tech
          ? tech.split(',').map((s) => s.trim()).filter(Boolean)
          : [],
        features: features
          ? features.split(/\r?\n|,/).map((s) => s.trim()).filter(Boolean)
          : [],
        gallery: gallery
          ? gallery
              .split(/\r?\n|,/)
              .map((s) => s.trim())
              .filter((u) => u.startsWith('http'))
              .map((downloadUrl) => ({ ...emptyFileRef(), downloadUrl }))
          : [],
        githubUrl: '',
        playStoreUrl: '',
        appStoreUrl: '',
        websiteUrl: '',
        accentColorValue: 0xff007bff,
        sortOrder: order++,
        isVisible: true,
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      });
      createdCount++;
    }
    if (order === 1) {
      console.log('Google Sheet "my project list" has 0 valid project rows (skipped).');
    }
  }

  console.log(`\n✅ Completed sync/seed. Created ${createdCount} Firestore document(s).`);
  process.exit(0);
}

run().catch((err) => {
  console.error('❌ Seed failed:', err);
  process.exit(1);
});
