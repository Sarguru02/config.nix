#! /usr/bin/env sh

_wls_names() {
  git worktree list --porcelain |
    awk '
      /^worktree / {
        name = $2
        sub(".*/", "", name)
        print name
      }
    '
}

wls() {
  local current="${${$(git rev-parse --show-toplevel)}:t}"

  _wls_names |
    awk -v cur="$current" '
    {
      if ($0 == cur)
        print "* " $0
      else
        print "  " $0
    }
  '
}

cw() {
  local root name

  root="$(git rev-parse --path-format=absolute --git-common-dir)" || return
  root="${root:h}"
  name="$1"

  if [[ -z "$name" ]]; then
    echo "usage: cw <worktree-name>"
    return 1
  fi

  if [[ "$name" == "${root:t}" ]]; then
    cd "$root"
  else
    cd "$root/.worktrees/$name"
  fi
}

wrm() {
  local root name wt_path

  root="$(git rev-parse --show-toplevel)" || return
  name="$1"

  [[ -z "$name" ]] && {
    echo "usage: wrm <worktree-name>"
    return 1
  }

  # prevent deleting main repo
  if [[ "$name" == "${root:t}" ]]; then
    echo "cannot remove main worktree"
    return 1
  fi

  wt_path="$root/.worktrees/$name"

  [[ ! -d "$wt_path" ]] && {
    echo "worktree not found: $name"
    return 1
  }

  git worktree remove "$wt_path"
}

mkwt() {
  local root branch wt_path

  branch="$1"
  [[ -z "$branch" ]] && { echo "usage: mkwt <branch>"; return 1 }

  root="$(git rev-parse --path-format=absolute --git-common-dir)" || return
  root="${root:h}"

  # ensure branch exists
  if ! git show-ref --verify --quiet "refs/heads/$branch"; then
    read -q "reply?Branch '$branch' does not exist. Create it? [y/N] "
    echo

    if [[ $reply =~ '^[Yy]$' ]]; then
      git branch "$branch" || return 1
    else
      echo "Aborted."
      return 1
    fi
  fi


  adjectives=(alpha beta gamma red blue green swift calm lunar cosmic)
  nouns=(falcon eagle river forest matrix vector beacon spark)

  mkdir -p "$root/.worktrees"


  adj=${adjectives[$((RANDOM % ${#adjectives[@]} + 1))]}
  noun=${nouns[$((RANDOM % ${#nouns[@]} + 1))]}

  name="${adj}-${noun}"
  wt_path="$root/.worktrees/$name"


  git worktree add "$wt_path" "$branch" || return 1

  echo $name
}

#compdef cw
_cw_completions(){
  local context state

  _arguments -C \
    '1:worktree:->worktree'

  case $state in 
    worktree)
      current="${${$(git rev-parse --show-toplevel)}:t}"
      worktrees=("${(@f)$(_wls_names)}")
      worktrees=("${(@)worktrees:#$current}")
      _describe 'worktrees' worktrees
      ;;
  esac
}
compdef _cw_completions cw

#compdef wrm
_wrm_completions(){
  local context state

  _arguments -C \
    '1:worktree:->worktree'

  case $state in
    worktree)
      current="${${$(git rev-parse --show-toplevel)}:t}"
      worktrees=("${(@f)$(_wls_names)}")
      worktrees=("${(@)worktrees:#$current}")
      _describe 'worktrees' worktrees
      ;;
  esac
}
compdef _wrm_completions wrm

#compdef mkwt
_mkwt() {
    local -a branches

    branches=("${(@f)$(
        git for-each-ref \
            --format='%(refname:short)' \
            refs/heads 2>/dev/null
    )}")

    _describe 'local branches' branches
}
compdef _mkwt mkwt
