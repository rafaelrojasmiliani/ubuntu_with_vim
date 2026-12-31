#!/bin/bash

plugins=(
    https://github.com/VundleVim/Vundle.vim.git                      # package manager
    https://github.com/junegunn/vim-easy-align.git                   # aligning with :EasyAlign
    https://github.com/jlanzarotta/bufexplorer.git                   # Change between buffers
    https://github.com/aklt/vim-substitute.git                       # substitute with ;;
    https://github.com/SirVer/ultisnips.git                          # snippets 1
    https://github.com/honza/vim-snippets.git                        # snippets database
    https://github.com/tpope/vim-fugitive.git                        # git
    https://github.com/sukima/xmledit.git                            # close xml tags
    https://github.com/junegunn/fzf.git                              # fast search
    https://github.com/junegunn/fzf.vim.git                          # fast search
    https://github.com/preservim/nerdtree.git                        # file explorer
    https://github.com/Xuyuanp/nerdtree-git-plugin.git               # file explorer with git info
    https://github.com/lfv89/vim-interestingwords.git                # highlight words
    https://github.com/andymass/vim-matchup.git                      # highlight and jump between matching keywords
    https://github.com/Glench/Vim-Jinja2-Syntax.git                  # Jinja syntax
    https://github.com/tpope/vim-dispatch.git                        # Async terminal, make qfix stuff
    https://github.com/Yggdroot/indentLine.git                       # indent lines
    https://github.com/tpope/vim-commentary.git                      # comment with gc / gcc
    https://github.com/tpope/vim-repeat.git                          # remaps .
    https://github.com/tpope/vim-surround.git                        # mappings to del, change and add surroundings
    # https://github.com/tpope/vim-unimpaired.git                    # bracket mappings
    # https://github.com/svermeulen/vim-cutlass.git                  # overrides delete operations
    https://github.com/svermeulen/vim-yoink.git                      # yank history
    https://github.com/mbbill/undotree.git                           # visualizes undo history
    # https://github.com/airblade/vim-gitgutter                      # shows a git diff in the sign column
    https://github.com/thinca/vim-editvar                            # edit a variable on the buffer
    https://github.com/powerline/powerline.git                       # fancy status line
    https://github.com/samoshkin/vim-find-files.git                  # find files with Find
    https://github.com/samoshkin/vim-mergetool.git
    https://github.com/kien/ctrlp.vim.git                            # fuzzy finder
    https://github.com/tacahiroy/ctrlp-funky.git                     # finds functions with CtrlPFunky
    https://github.com/sheerun/vim-polyglot.git
    https://github.com/tpope/vim-markdown.git
    https://github.com/kamykn/spelunker.vim.git
    https://github.com/blueyed/vim-diminactive.git
    # https://github.com/rickhowe/spotdiff.vim.git
    # https://github.com/rickhowe/diffchar.vim.git
    https://github.com/hahdookin/miniterm.vim.git
    https://github.com/rbong/vim-flog.git
    https://github.com/rhysd/git-messenger.vim.git
    https://github.com/tommcdo/vim-fubitive.git
    https://github.com/shumphrey/fugitive-gitlab.vim.git
    https://github.com/tpope/vim-rhubarb.git
    https://github.com/jpalardy/vim-slime.git
    https://github.com/bbrtj/vim-jsonviewer.git
    https://github.com/gyim/vim-boxdraw.git
    https://github.com/rafaelrojasmiliani/vira.git
)

main() {
    set -xeu
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

    mkdir -p /etc/vim/bundle /etc/vim/after/plugin

    for plugin in "${plugins[@]}"; do
        git clone --recurse-submodules -j8 "$plugin" \
            "/etc/vim/bundle/$(basename "$plugin" .git)"
    done

    # --------------  fzf
    cd /etc/vim/bundle/fzf && ./install --all

    # --------------  base dotfiles & static vimrc
    cp "${SCRIPT_DIR}/vimrc" /etc/vim/vimrc
    cp "${SCRIPT_DIR}/after.vim" /etc/vim/after/plugin/
    cat "${SCRIPT_DIR}/bashrc" >>/etc/bash.bashrc
    cat "${SCRIPT_DIR}/gitconfig" >/etc/gitconfig

    # --------------  cleanup & permissions
    find /etc/vim/bundle -type d -name ".git" -exec rm -rf {} +
    chmod 777 /etc/vim/ /etc/vim/vimrc /etc/vim/bundle/
}

main
