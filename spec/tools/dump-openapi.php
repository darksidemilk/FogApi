<?php
/**
 * Writes FOG's OpenAPI document from a fogproject checkout, with no server,
 * no database and no configuration.
 *
 * MIT License. Copyright (c) FOG Project.
 *
 * The bootstrap is the checkout's own test harness
 * (tests/lib/fog-test-harness.php), the same one fogproject's OpenAPI tests
 * use, with its fake database. So the checkout must have the PSR-4 layout and
 * the v1 (and for --api v2, the v2) document. Older layouts are not supported.
 *
 * The output depends only on the commit and the options: servers[0].url is a
 * placeholder or a relative path, info.x-fog-version is --version, and no
 * plugin hooks fire, so it describes stock FOG.
 *
 * Usage:
 *   php dump-openapi.php --web <fogproject>/packages/web --api v1|v2
 *                        [--oas 3.0] [--version X] [--out FILE]
 *
 *   --oas 3.0  v1 only: the server's own OpenAPI 3.0 form of the v1 document
 *              (the one Swagger UI reads). Generators that cannot read 3.1
 *              use this. It has no `webhooks`.
 *
 * Exit status 0 on success, 2 on bad usage, 1 on generation failure.
 */

$opts = getopt('', ['web:', 'api:', 'oas:', 'version:', 'out:']);
$web = rtrim((string)($opts['web'] ?? ''), '/');
$api = (string)($opts['api'] ?? '');
$oas = (string)($opts['oas'] ?? '3.1');
$version = (string)($opts['version'] ?? 'snapshot');
$out = (string)($opts['out'] ?? '');

$harness = dirname($web, 2) . '/tests/lib/fog-test-harness.php';
if (!in_array($api, ['v1', 'v2'], true)
    || !in_array($oas, ['3.0', '3.1'], true)
    || ('3.0' === $oas && 'v1' !== $api)
    || '' === $web
    || !is_file($harness)
) {
    fwrite(
        STDERR,
        "usage: php dump-openapi.php --web <fogproject>/packages/web"
        . " --api v1|v2 [--oas 3.0 (v1 only)] [--version X] [--out FILE]\n"
    );
    exit(2);
}

// Notices go to stderr so they can never end up inside the document.
ini_set('display_errors', 'stderr');
// The same float spelling on every host.
ini_set('serialize_precision', '-1');

// Without the gettext extension, FOG has no _(). With no text domain bound,
// gettext returns the msgid, so this is the same answer.
if (!function_exists('_')) {
    function _($message)
    {
        return $message;
    }
}

require $harness;

try {
    FogTestHarness::boot('sdk-dump');
    FogTestHarness::fakeDb();
    define('FOG_VERSION', $version);
    // Only the v1 server URL reads these. A placeholder, so a pin can not be
    // mistaken for the description of a real server.
    FogTestHarness::setStatic('FOGBase', 'httpproto', 'https');
    FogTestHarness::setStatic('FOGBase', 'httphost', 'fog.example.invalid');

    $document = 'v2' === $api
        ? \FOG\Router\V2OpenAPI::document()
        : \FOG\Router\OpenAPI::document(true, '3.0' === $oas);

    $json = json_encode(
        $document,
        JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE
    );
    if (false === $json) {
        throw new RuntimeException(json_last_error_msg());
    }
} catch (\Throwable $e) {
    fwrite(
        STDERR,
        sprintf(
            "FAIL: %s: %s\n  at %s:%d\n",
            get_class($e),
            $e->getMessage(),
            $e->getFile(),
            $e->getLine()
        )
    );
    FogTestHarness::verdict(1);
}
$json .= "\n";

if ('' === $out) {
    echo $json;
    FogTestHarness::verdict(0);
}
if (false === file_put_contents($out, $json)) {
    fwrite(STDERR, "FAIL: could not write $out\n");
    FogTestHarness::verdict(1);
}
$operations = 0;
foreach ($document['paths'] as $item) {
    $operations += count(
        array_intersect_key(
            (array)$item,
            array_flip(['get', 'put', 'post', 'delete', 'patch', 'head', 'options'])
        )
    );
}
fwrite(
    STDERR,
    sprintf(
        "wrote %s: %d paths, %d operations, %d schemas, %d bytes\n",
        $out,
        count($document['paths']),
        $operations,
        count($document['components']['schemas']),
        strlen($json)
    )
);
FogTestHarness::verdict(0);
