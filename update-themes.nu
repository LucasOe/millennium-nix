def get_hash [url: string] {
    nurl --hash --fetcher fetchzip $url
}

def fetch_themes [] {
    http get "https://raw.githubusercontent.com/SteamClientHomebrew/ThemeDatabase/refs/heads/main/metadata.json"
    | get themes
    | sort-by repo --ignore-case
}

# https://docs.github.com/en/rest/commits/commits#list-commits
def fetch_release [owner: string, repo: string] {
    let commit = gh api $"/repos/($owner)/($repo)/commits"
    | from json
    | first

    let homepage = $"https://github.com/($owner)/($repo)"
    let archive = $"https://github.com/($owner)/($repo)/archive/($commit.sha).tar.gz"
    let hash = (get_hash $archive)

    return {
        name: ($repo | str kebab-case)
        version: ($commit.sha | str substring 0..7)
        homepage: $homepage
        url: $archive
        date: $commit.commit.committer.date
        hash: $hash
    }
}

def fetch_releases [] {
    fetch_themes | each {|theme| fetch_release $theme.owner $theme.repo }
}

fetch_releases | to json | save -f latest-themes.json
