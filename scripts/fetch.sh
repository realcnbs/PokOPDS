# Sourced by the runtime and release builds.
fetch() {
    if [ ! -f "$1" ]; then
        curl --fail --location --retry 3 --output "$1.part" "$2"
        echo "$3  $1.part" | sha256sum -c -
        mv -- "$1.part" "$1"
    fi
    echo "$3  $1" | sha256sum -c -
}
