import 'package:flutter_test/flutter_test.dart';
import 'package:screenguard/update_check.dart';

void main() {
  test('versions compare numerically, dev never updates', () {
    expect(isNewer('0.0.16', '0.0.15'), true);
    expect(isNewer('v0.0.16', '0.0.15'), true);
    expect(isNewer('0.0.10', '0.0.9'), true); // not as strings
    expect(isNewer('0.1.0', '0.0.99'), true);
    expect(isNewer('0.0.15', '0.0.15'), false);
    expect(isNewer('0.0.14', '0.0.15'), false);
    expect(isNewer('0.0.16', 'dev'), false);
    expect(isNewer('nightly', '0.0.15'), false);
  });

  test('latest release: the APK of a newer, published release', () {
    Map<String, dynamic> release(String tag, {bool draft = false, bool pre = false, bool apk = true}) => {
          'tag_name': tag,
          'draft': draft,
          'prerelease': pre,
          'html_url': 'https://github.com/adambie/screenguard-mobile/releases/tag/$tag',
          'assets': [
            if (apk) {'browser_download_url': 'https://github.com/x/screenguard-android-${tag.substring(1)}.apk'},
            {'browser_download_url': 'https://github.com/x/notes.txt'},
          ],
        };
    final u = updateFrom(release('v0.0.16'), '0.0.15')!;
    expect(u.version, '0.0.16');
    expect(u.url, 'https://github.com/x/screenguard-android-0.0.16.apk');
    expect(updateFrom(release('v0.0.16', apk: false), '0.0.15')!.url, endsWith('/releases/tag/v0.0.16'));
    expect(updateFrom(release('v0.0.15'), '0.0.15'), isNull);
    expect(updateFrom(release('v0.0.16', draft: true), '0.0.15'), isNull);
    expect(updateFrom(release('v0.0.16', pre: true), '0.0.15'), isNull);
    expect(updateFrom(<String, dynamic>{}, '0.0.15'), isNull);
  });
}
