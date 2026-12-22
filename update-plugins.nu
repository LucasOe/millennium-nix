def get_hash_fetchzip [url: string] {
    # fetchzip may fail if the archive includes backslashes as path separators
    try { nurl --hash --fetcher fetchzip --arg stripRoot false $url }
}

def get_hash_fetchurl [url: string] {
    try { nurl --hash --fetcher fetchurl $url }
}

def fetch_plugins [] {
    http get "https://raw.githubusercontent.com/SteamClientHomebrew/PluginDatabase/refs/heads/main/.gitmodules"
    | git config list --file -
    | lines
    | parse 'submodule.plugins/{name}.url=https://github.com/{owner}/{repo}'
    | update repo { str replace '.git' '' }
    | sort-by name --ignore-case
}

# https://docs.github.com/en/rest/releases/releases#list-releases
def fetch_release [name: string, owner: string, repo: string] {
    let release = (
        gh api $"/repos/($owner)/($repo)/releases"
        | from json
        | sort-by published_at
        | last
    )

    if ($release.assets? | is-not-empty) {
        let homepage = $"https://github.com/($owner)/($repo)"
        let url = $release.assets.0.browser_download_url

        match ($url | path parse | get extension) {
            star => {
                name: ($name | str kebab-case)
                version: $release.tag_name
                homepage: $homepage
                url: $url
                date: $release.published_at
                hash: (get_hash_fetchurl $url)
                type: "star"
            }
            zip => {
                name: ($name | str kebab-case)
                version: $release.tag_name
                homepage: $homepage
                url: $url
                date: $release.published_at
                hash: (get_hash_fetchzip $url)
                type: "zip"
            }
            _ => null
        }
    }
}

def fetch_releases [] {
    fetch_plugins
    | each {|plugin| fetch_release $plugin.name $plugin.owner $plugin.repo }
    | where hash != null
}

fetch_releases | to json | save -f latest-plugins.json
