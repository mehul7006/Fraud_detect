-- 13.13: signing certificates of official apps, read 2026-11-25 with `apksigner verify --print-certs` from copies
-- installed by Google Play on a POCO M6 Pro (Android 15). Google Play's shared source-stamp certificate is NOT
-- included (every Play app carries it). Several certs = the developer's key rotation lineage (old + new key).
-- The seeder only adds missing rows, so existing databases get the certificates here.
UPDATE official_apps SET cert_sha256 = 'f0fd6c5b410f25cb25c3b53346c8972fae30f8ee7411df910480ad6b2d60db83' WHERE package_name = 'com.android.chrome' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '6a2f65ec694a6a632acdcb5080912a565f903d4b8d83f0eb8e44fbdf2660d8e1,a2a1ad7ba7f41dfca4514e2afeb90691719af6d0fdbed4b09bbf0ed897701ceb' WHERE package_name = 'com.google.android.apps.youtube.music' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '7ce83c1b71f3d572fed04c8d40c5cb10ff75e6d87d9df6fbd53f0468c2905053,f0fd6c5b410f25cb25c3b53346c8972fae30f8ee7411df910480ad6b2d60db83' WHERE package_name = 'com.google.android.gm' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '7ce83c1b71f3d572fed04c8d40c5cb10ff75e6d87d9df6fbd53f0468c2905053,f0fd6c5b410f25cb25c3b53346c8972fae30f8ee7411df910480ad6b2d60db83' WHERE package_name = 'com.google.android.googlequicksearchbox' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '3d7a1223019aa39d9ea0e3436ab7c0896bfb4fb679f4de5fe7c23f326c8f994a,5aad2bee6db95d17e05a08d7d1e64c10a1511879154483916b6ae6c7fd9cb0c6' WHERE package_name = 'com.google.android.youtube' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '3987d043d10aefaf5a8710b3671418fe57e0e19b653c9df82558feb5ffce5d44,fb920d381bee1b2093f27dc8f13d994da629dc91887d0529b35c9a2dc4f4a6c2' WHERE package_name = 'com.whatsapp' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = 'b2e6bc0c730b88aaffbd5bf522f792dda5c82f5fb814e5c3688c32670c28681e' WHERE package_name = 'in.startv.hotstar' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '49c1522548ebacd46ce322b6fd47f6092bb745d0f88082145caf35e14dcc38e1' WHERE package_name = 'org.telegram.messenger' AND (cert_sha256 IS NULL OR cert_sha256 = '');
