import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/admin/widgets/admin_form_fields.dart';
import 'package:code_way/core/config/imagekit_config.dart';
import 'package:code_way/core/data/default_portfolio_data.dart';
import 'package:code_way/core/models/inquiry_model.dart';
import 'package:code_way/core/models/portfolio_profile_model.dart';
import 'package:code_way/core/models/project_model.dart';
import 'package:code_way/core/models/site_settings_model.dart';
import 'package:code_way/core/models/social_link_model.dart';
import 'package:code_way/core/models/storage_file_ref.dart';
import 'package:code_way/core/services/storage_service.dart';
import 'package:code_way/core/utils/validators.dart';

void main() {
  group('Core Data Models', () {
    test('StorageFileRef handles empty, legacy string, and map serialization',
        () {
      const empty = StorageFileRef();
      expect(empty.isEmpty, isTrue);
      expect(empty.isNotEmpty, isFalse);

      final legacy = StorageFileRef.fromMap('https://example.com/photo.png');
      expect(legacy.downloadUrl, 'https://example.com/photo.png');
      expect(legacy.isNotEmpty, isTrue);

      final ref = StorageFileRef(
        downloadUrl: 'https://firebasestorage.googleapis.com/v0/b/test/o/a.png',
        storagePath: 'projects/p1/cover/a.png',
        fileName: 'a.png',
        contentType: 'image/png',
        fileSize: 2048,
      );
      final map = ref.toMap();
      final roundTrip = StorageFileRef.fromMap(map);
      expect(roundTrip.downloadUrl, ref.downloadUrl);
      expect(roundTrip.storagePath, ref.storagePath);
      expect(roundTrip.fileName, 'a.png');
      expect(roundTrip.contentType, 'image/png');
      expect(roundTrip.fileSize, 2048);
    });

    test('PortfolioProfileModel prefers uploaded resumeFile over legacy url',
        () {
      final profile = PortfolioProfileModel(
        fullName: 'Sadiqali N.M',
        designation: 'Flutter Developer',
        professionalTitle: 'Flutter Developer | Mobile Application Developer',
        heroHeadline: 'Building Apps',
        heroSubtitle: 'Android & iOS',
        aboutBiography: 'Bio',
        focusStatement: 'Focus',
        experienceYears: '1.6',
        emailAddress: 'sadiqli46221@gmail.com',
        phoneNumber: '9207564536',
        resumeUrl: 'https://example.com/old.pdf',
        resumeFile: const StorageFileRef(
          downloadUrl: 'https://example.com/new.pdf',
          storagePath: 'portfolio/resume/cv.pdf',
        ),
      );

      expect(profile.effectiveResumeUrl, 'https://example.com/new.pdf');

      final map = profile.toMap();
      final parsed = PortfolioProfileModel.fromMap(map);
      expect(parsed.fullName, 'Sadiqali N.M');
      expect(parsed.experienceYears, '1.6');
      expect(parsed.effectiveResumeUrl, 'https://example.com/new.pdf');
    });

    test('ProjectModel round-trips fields, gallery URLs, and visibility', () {
      const project = ProjectModel(
        id: 'proj-1',
        title: 'Task Tracker App',
        shortDescription: 'Cross-platform Flutter task manager',
        fullDescription: 'Full details here',
        category: 'Mobile App',
        coverImage: StorageFileRef(
          downloadUrl: 'https://example.com/cover.png',
          storagePath: 'projects/proj-1/cover/cover.png',
        ),
        technologies: ['Flutter', 'Firebase'],
        features: ['Offline sync', 'Push notifications'],
        gallery: [
          StorageFileRef(downloadUrl: 'https://example.com/g1.png'),
          StorageFileRef(downloadUrl: ''),
        ],
        githubUrl: 'https://github.com/sadiqali4536/task-app',
        sortOrder: 1,
        isVisible: true,
      );

      expect(project.displayDescription, 'Full details here');
      expect(project.galleryUrls, ['https://example.com/g1.png']);

      final parsed = ProjectModel.fromMap(project.toMap(), id: 'proj-1');
      expect(parsed.id, 'proj-1');
      expect(parsed.title, 'Task Tracker App');
      expect(parsed.technologies, ['Flutter', 'Firebase']);
      expect(parsed.features, ['Offline sync', 'Push notifications']);
      expect(parsed.sortOrder, 1);
      expect(parsed.isVisible, isTrue);
    });

    test('SocialLinkModel and SiteSettingsModel serialize cleanly', () {
      const link = SocialLinkModel(
        id: 'gh',
        platform: 'github',
        label: 'GitHub',
        url: 'https://github.com/sadiqali4536',
        sortOrder: 1,
      );
      final parsedLink = SocialLinkModel.fromMap(link.toMap(), id: 'gh');
      expect(parsedLink.platform, 'github');
      expect(parsedLink.url, 'https://github.com/sadiqali4536');

      const settings = SiteSettingsModel(
        footerTagline: 'Flutter Developer',
        copyrightText: '© 2026 Sadiqali N.M',
        additionalLinks: [
          FooterLinkItem(label: 'Play Store', url: 'https://play.google.com'),
        ],
      );
      final parsedSettings = SiteSettingsModel.fromMap(settings.toMap());
      expect(parsedSettings.additionalLinks.length, 1);
      expect(parsedSettings.additionalLinks.first.label, 'Play Store');
    });

    test('InquiryModel toCreateMap enforces initial unread/unreplied flags',
        () {
      const inquiry = InquiryModel(
        id: '',
        name: 'John Doe',
        email: 'john@example.com',
        project: 'Need a Flutter e-commerce mobile app.',
        isRead: true, // Ignored in toCreateMap for security rules
        isReplied: true,
      );
      final payload = inquiry.toCreateMap();
      expect(payload['name'], 'John Doe');
      expect(payload['email'], 'john@example.com');
      expect(payload['isRead'], isFalse);
      expect(payload['isReplied'], isFalse);
      expect(payload.containsKey('createdAt'), isTrue);
    });
  });

  group('Validators', () {
    test('Email validator accepts valid emails and rejects invalid input', () {
      expect(AppValidators.isValidEmail('sadiqli46221@gmail.com'), isTrue);
      expect(AppValidators.isValidEmail('invalid-email'), isFalse);
      expect(AppValidators.isValidEmail(''), isFalse);
      expect(AppValidators.isValidEmail('a@b'), isFalse);
    });

    test('URL validator allows safe schemes and rejects unsafe schemes', () {
      expect(AppValidators.isValidLaunchUrl('https://github.com/sadiqali4536'),
          isTrue);
      expect(AppValidators.isValidLaunchUrl('http://localhost:8080'), isTrue);
      expect(AppValidators.isValidLaunchUrl('mailto:sadiqli46221@gmail.com'),
          isTrue);
      expect(AppValidators.isValidLaunchUrl('javascript:alert(1)'), isFalse);
      expect(AppValidators.isValidLaunchUrl('not-a-url'), isFalse);
      expect(AppValidators.validateRequiredUrl(''), 'URL is required');
      expect(AppValidators.validateOptionalUrl(''), isNull);
    });
  });

  group('Default Portfolio Data Integrity', () {
    test('Matches verified personal branding and catalog counts', () {
      expect(DefaultPortfolioData.profile.fullName, 'Sadiqali N.M');
      expect(DefaultPortfolioData.profile.designation, 'Flutter Developer');
      expect(DefaultPortfolioData.profile.experienceYears, '1.6');
      expect(DefaultPortfolioData.skills.length, 16);
      expect(DefaultPortfolioData.services.length, 6);
      expect(DefaultPortfolioData.clients.length, 19);
      expect(DefaultPortfolioData.highlights.length, 3);
      expect(DefaultPortfolioData.socialLinks, isNotEmpty);
    });
  });

  group('Admin Reusable Widgets', () {
    testWidgets('AdminStringListEditor adds and removes tags', (tester) async {
      List<String> current = ['Flutter'];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => AdminStringListEditor(
                label: 'Technologies',
                hint: 'Add tech',
                items: current,
                onChanged: (updated) => setState(() => current = updated),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Flutter'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Firebase');
      await tester.tap(find.text('Add'));
      await tester.pump();

      expect(current, ['Flutter', 'Firebase']);
      expect(find.text('Firebase'), findsOneWidget);
    });

    testWidgets('AdminErrorState triggers retry callback', (tester) async {
      bool retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdminErrorState(
              message: 'Network failure',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );

      expect(find.text('Network failure'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(retried, isTrue);
    });

    testWidgets(
        'AdminTextFormField validates, supports read-only badge, and uses AdminFormTheme',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminFormTheme.themeData,
          home: Scaffold(
            body: Form(
              key: formKey,
              child: Column(
                children: [
                  AdminTextFormField(
                    controller: controller,
                    label: 'Project Title',
                    hintText: 'Enter title',
                    isRequired: true,
                    validator: (v) =>
                        AppValidators.validateRequired(v, 'Project Title'),
                  ),
                  const AdminTextFormField(
                    initialValue: 'Locked field',
                    label: 'System ID',
                    readOnly: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Project Title *'), findsOneWidget);
      expect(find.text('Read-only'), findsOneWidget);

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Project Title is required'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'My App');
      expect(formKey.currentState!.validate(), isTrue);
      controller.dispose();
    });

    testWidgets('AdminDropdownFormField updates selection cleanly',
        (tester) async {
      String selected = 'github';

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminFormTheme.themeData,
          home: Scaffold(
            body: AdminDropdownFormField<String>(
              initialValue: selected,
              label: 'Platform',
              isRequired: true,
              items: const [
                DropdownMenuItem(value: 'github', child: Text('GitHub')),
                DropdownMenuItem(value: 'linkedin', child: Text('LinkedIn')),
              ],
              onChanged: (v) {
                if (v != null) selected = v;
              },
            ),
          ),
        ),
      );

      expect(find.text('Platform *'), findsOneWidget);
      await tester.tap(find.text('GitHub'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('LinkedIn').last);
      await tester.pumpAndSettle();

      expect(selected, 'linkedin');
    });

    testWidgets(
        'AdminResponsiveRow switches between Row (desktop) and Column (mobile)',
        (tester) async {
      Widget buildAtWidth(double width) {
        return MaterialApp(
          theme: AdminFormTheme.themeData,
          home: Scaffold(
            body: SizedBox(
              width: width,
              child: const AdminResponsiveRow(
                first: AdminTextFormField(label: 'Field One'),
                second: AdminTextFormField(label: 'Field Two'),
              ),
            ),
          ),
        );
      }

      await tester.pumpWidget(buildAtWidth(900));
      final topDesktop1 = tester.getTopLeft(find.text('Field One')).dy;
      final topDesktop2 = tester.getTopLeft(find.text('Field Two')).dy;
      expect(topDesktop1, equals(topDesktop2));

      await tester.pumpWidget(buildAtWidth(380));
      final topMobile1 = tester.getTopLeft(find.text('Field One')).dy;
      final topMobile2 = tester.getTopLeft(find.text('Field Two')).dy;
      expect(topMobile2, greaterThan(topMobile1));
    });
  });

  group('ImageKit Media Workflow', () {
    test('StorageFileRef serializes ImageKit metadata cleanly', () {
      const ref = StorageFileRef(
        downloadUrl: 'https://ik.imagekit.io/ymugeqxzm/portfolio/demo.png',
        storagePath: '/portfolio/demo.png',
        imageKitFileId: 'ik_file_12345678',
        fileName: 'demo.png',
        contentType: 'image/png',
        fileSize: 4096,
      );

      final map = ref.toMap();
      expect(map['imageUrl'], ref.downloadUrl);
      expect(map['imageKitFileId'], 'ik_file_12345678');
      expect(map['imageKitFilePath'], '/portfolio/demo.png');

      final parsed = StorageFileRef.fromMap(map);
      expect(parsed.imageUrl, ref.downloadUrl);
      expect(parsed.imageKitFileId, 'ik_file_12345678');
      expect(parsed.imageKitFilePath, '/portfolio/demo.png');
      expect(parsed.referenceKey, 'ik_file_12345678');
      expect(ImageKitConfig.urlEndpoint, 'https://ik.imagekit.io/ymugeqxzm');
      expect(ImageKitConfig.imageKitId, 'ymugeqxzm');
    });

    test('Upload -> Replace -> Delete workflows preserve data integrity',
        () async {
      final pngBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2, 3, 4]);
      final deletedFileIds = <String>[];

      final client = MockClient((req) async {
        expect(req.headers['Authorization'], 'Bearer fake-admin-token');
        if (req.url.path.endsWith('/upload')) {
          return http.Response(
            jsonEncode({
              'imageUrl': 'https://ik.imagekit.io/ymugeqxzm/clients/new.png',
              'imageKitFileId': 'ik_new_99999999',
              'imageKitFilePath': '/clients/new.png',
              'fileName': 'new.png',
              'contentType': 'image/png',
              'fileSize': pngBytes.length,
            }),
            200,
          );
        }
        if (req.url.path.endsWith('/delete')) {
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          final fileId = body['fileId'].toString();
          if (fileId == 'ik_fail_delete') {
            return http.Response(
              jsonEncode({'error': 'ImageKit upstream error'}),
              502,
            );
          }
          deletedFileIds.add(fileId);
          return http.Response(jsonEncode({'deleted': true}), 200);
        }
        return http.Response('Not found', 404);
      });

      final service = StorageService(
        httpClient: client,
        backendBaseUrl: 'http://localhost:8787',
        idTokenProvider: () async => 'fake-admin-token',
      );

      const oldRef = StorageFileRef(
        downloadUrl: 'https://ik.imagekit.io/ymugeqxzm/clients/old.png',
        storagePath: '/clients/old.png',
        imageKitFileId: 'ik_old_11111111',
      );

      // 1. Replace workflow: upload new -> save Firestore -> delete old
      StorageFileRef? savedRef;
      final replaceRes = await service.replaceMediaFlow(
        oldRef: oldRef,
        folder: 'clients',
        fileName: 'logo.png',
        bytes: pngBytes,
        persistToFirestore: (ref) async {
          savedRef = ref;
        },
      );

      expect(savedRef?.imageKitFileId, 'ik_new_99999999');
      expect(replaceRes.newRef.imageUrl,
          'https://ik.imagekit.io/ymugeqxzm/clients/new.png');
      expect(deletedFileIds, ['ik_old_11111111']);

      // 2. Delete failure safety: Firestore removal MUST NOT run when ImageKit delete fails
      bool firestoreRemoved = false;
      const failRef = StorageFileRef(
        downloadUrl: 'https://ik.imagekit.io/ymugeqxzm/clients/keep.png',
        storagePath: '/clients/keep.png',
        imageKitFileId: 'ik_fail_delete',
      );
      await expectLater(
        service.deleteMediaFlow(
          oldRef: failRef,
          persistRemovalToFirestore: () async {
            firestoreRemoved = true;
          },
        ),
        throwsA(isA<MediaOperationException>()),
      );
      expect(firestoreRemoved, isFalse);

      // 3. Delete success removes ImageKit fileId first, then updates Firestore
      await service.deleteMediaFlow(
        oldRef: replaceRes.newRef,
        persistRemovalToFirestore: () async {
          firestoreRemoved = true;
        },
      );
      expect(firestoreRemoved, isTrue);
      expect(deletedFileIds, ['ik_old_11111111', 'ik_new_99999999']);
    });
  });
}
