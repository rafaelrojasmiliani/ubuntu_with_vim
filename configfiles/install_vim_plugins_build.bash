#!/bin/bash

plugins=(
    https://github.com/ycm-core/YouCompleteMe.git # autocompleter
    https://github.com/vim-latex/vim-latex.git    # latex tools
    # https://github.com/include-what-you-use/include-what-you-use.git # include what you use
    https://github.com/preservim/tagbar.git        # tag bar
    https://github.com/dense-analysis/ale.git      # linter
    https://github.com/puremourning/vimspector.git # debugger
    https://github.com/kkoomen/vim-doge.git        # automatic documentation generation
    https://github.com/ilyachur/cmake4vim.git      # cmake tools
    https://github.com/liuchengxu/vim-clap.git     # fuzzy finder
    # https://github.com/liuchengxu/vista.vim                        # tag viewer
    https://github.com/stevearc/vim-arduino.git # arduino interface
    https://github.com/ilyachur/gtest-vim
    https://github.com/Yohannfra/Vim-Goto-Header.git # switch between header and source
    https://github.com/udalov/kotlin-vim.git
    https://github.com/ludovicchabant/vim-gutentags.git
    https://github.com/skywind3000/gutentags_plus.git
    https://github.com/github/copilot.vim.git
    https://github.com/rafaelrojasmiliani/ctags-difftastic-semantic-diff-vim
    https://github.com/cpiger/NeoDebug.git
    # https://github.com/ggml-org/llama.vim.git                      # requires Vim >= 9.1
)

main() {
    set -xeu
    export PIP_BREAK_SYSTEM_PACKAGES=1
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

    for plugin in "${plugins[@]}"; do
        git clone --recurse-submodules -j8 "$plugin" \
            "/etc/vim/bundle/$(basename "$plugin" .git)"
    done

    DISTRIB_RELEASE=$(lsb_release -sr 2>/dev/null)

    # --------------  vimspector
    cd /etc/vim/bundle/vimspector &&
        python3 install_gadget.py \
            --enable-c --enable-cpp --enable-python --sudo

    # --------------  youcompleteme
    # YCM builds its mrab-regex submodule with setup.py, which requires
    # setuptools > 77.0.3 (PEP 639 license expression), which in turn requires
    # packaging >= 24.2. Use temporary copies via PYTHONPATH so the apt-managed
    # versions stay untouched.
    cd /etc/vim/bundle/YouCompleteMe
    ycm_build_deps=$(mktemp -d)
    if [[ ${DISTRIB_RELEASE%%.*} -lt 24 ]]; then
        git checkout legacy-vim-8.2
    else
        pip3 install --no-cache-dir --target "$ycm_build_deps" \
            "setuptools>77.0.3" "packaging>=24.2"
    fi
    git submodule update --init --recursive &&
        PYTHONPATH="$ycm_build_deps" python3 install.py --java-completer --clangd-completer --force-sudo --verbose
    rm -rf "$ycm_build_deps"

    YCMC=$(find /etc/vim/bundle/YouCompleteMe/third_party/ycmd/ -name 'ycm_c*.so')
    patchelf --set-rpath "/etc/vim/bundle/YouCompleteMe/third_party/ycmd/third_party/clang/lib" "$YCMC"

    # --------------  install maple with cargo and vim-clap
    source /root/.cargo/env
    cd /etc/vim/bundle/vim-clap && cargo build --release
    rm -rf /etc/vim/bundle/vim-clap/target/release/{build,deps,examples,incremental,.fingerprint} \
        /root/.cargo/registry /root/.cargo/git

    # --------------  install ycm lsp
    export NVM_DIR=/opt/nvm
    source /opt/nvm/nvm.sh
    cd /etc/vim
    git clone https://github.com/ycm-core/lsp-examples.git
    cd lsp-examples
    python3 ./install.py --enable-bash --enable-cmake --enable-docker

    # --------------  dev dotfiles
    cp "${SCRIPT_DIR}/ctags" /etc/vim/
    cp "${SCRIPT_DIR}/cmake_kits.cmake" /etc/vim/
    cp "${SCRIPT_DIR}/ycm_extra_conf.py" /etc/vim/ycm_extra_conf.py
    if [[ -d /etc/gdb ]]; then
        cp "${SCRIPT_DIR}/gdbinit" /etc/gdb/
        cp "${SCRIPT_DIR}/printers.py" /etc/gdb/
    fi

    # --------------  install doge
    if [[ ! -d /opt/msvc ]]; then
        /etc/vim/bundle/vim-doge/scripts/install.sh /etc/vim/bundle/vim-doge
    fi

    # --------------  cleanup & permissions
    find /etc/vim/bundle/vimspector/gadgets/linux/download \
        -type f \( -name "*.zip" -o -name "*.vsix" -o -name "*.tar.gz" \) -delete 2>/dev/null || true
    npm cache clean --force || true
    rm -rf /root/.npm
    find /etc/vim/bundle -type f \( -name "*.a" -o -name "*.o" \) -delete
    find /etc/vim/bundle /etc/vim/lsp-examples -type d -name ".git" -exec rm -rf {} +
    chmod 777 /etc/vim/ /etc/vim/vimrc /etc/vim/bundle/
}

main
