def to_sri [hash: string] {
    nix hash convert --hash-algo sha256 --to sri $hash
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
                hash: (to_sri (nix-prefetch-url --type sha256 $url))
                type: "star"
            }
            zip => {
                name: ($name | str kebab-case)
                version: $release.tag_name
                homepage: $homepage
                url: $url
                date: $release.published_at
                hash: (to_sri (nix-prefetch-url --type sha256 --unpack $url))
                type: "zip"
            }
            _ => null
        }
    }
}

def fetch_releases [] {
    fetch_plugins | each {|plugin| fetch_release $plugin.name $plugin.owner $plugin.repo }
}

fetch_releases | to json | save -f latest-plugins.json
