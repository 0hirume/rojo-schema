const ARCHIVE = "rojo-schema-x86_64-unknown-linux-gnu.tar.xz"

const ARTIFACTS = [
    project.schema.json
    model.schema.json
]

def main []: nothing -> nothing {
    let directory = $env.RUNNER_TEMP | path join rojo-schema
    let archive = $directory | path join $ARCHIVE

    gh release download $env.RELEASE_TAG --pattern $ARCHIVE --pattern $"($ARCHIVE).sha256" --dir $directory

    let expected = open --raw $"($archive).sha256" | parse "{digest} {name}" | get --optional 0.digest

    if (open --raw $archive | hash sha256) != $expected {
        error make $"checksum mismatch: ($archive)"
    }

    tar --extract --file $archive --directory $directory --strip-components=1
    ^($directory | path join rojo-schema) generate

    let files = $ARTIFACTS | each {|name|
        let path = [dist $name] | path join

        if not ($path | path exists) {
            error make $"missing artifact: ($path)"
        }

        $path
    }

    if ("site" | path exists) {
        rm --recursive site
    }

    mkdir site/latest

    for file in $files {
        cp $file site/latest
    }
}
