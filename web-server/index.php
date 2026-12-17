
<?php
$jsonFile = __DIR__ . '/versions.json';

if (!file_exists($jsonFile)) {
    http_response_code(500);
    die('versions.json not found.');
}

$data = json_decode(file_get_contents($jsonFile), true);

if (!is_array($data)) {
    http_response_code(500);
    die('Invalid versions.json.');
}

foreach ($data as $clientName => $versions) {
    if (!preg_match('/^[a-zA-Z0-9_-]+$/', $clientName)) {
        continue;
    }

    $clientDir = __DIR__ . '/' . $clientName;

    if (!is_dir($clientDir)) {
        continue;
    }

    foreach ($versions as $version => $description) {
        if (in_array($version, ['total', 'latest'], true)) {
            continue;
        }

        if (!preg_match('/^v[0-9]+\.[0-9]+\.[0-9]+$/', $version)) {
            continue;
        }

        $versionDir = $clientDir . '/' . $version;
        $jarFile = $versionDir . '/latest.jar';
        $md5File = $jarFile . '.md5';

        if (!is_file($jarFile)) {
            continue;
        }

        $md5 = md5_file($jarFile);

        if ($md5 !== false) {
            file_put_contents($md5File, $md5);
        }
    }
}

header('Content-Type: application/json; charset=utf-8');

echo json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES);
?>
