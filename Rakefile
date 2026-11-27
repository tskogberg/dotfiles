DO_NOT_SYMLINK = %w[
  oh-my-zsh
  oh-my-zsh-custom
  .gitignore
  extras
  herdr.toml
  Rakefile
  README.markdown
  vim
]


def error(text)
  STDERR.puts "!  #{text}"
end

def info(text)
  STDOUT.puts "*  #{text}"
end

def info_rm(text)
  STDOUT.puts "x  #{text}"
end

def switch_to_zsh
  if ENV["SHELL"] =~ /zsh/
    puts "using zsh"
  else
    puts "switching to zsh"
    system %Q{chsh -s `which zsh` tomas}
  end
end

def install_oh_my_zsh
  if File.exist?(File.join(ENV['HOME'], ".oh-my-zsh"))
    puts "found ~/.oh-my-zsh"
  else
    puts "installing oh-my-zsh"
    system %Q{git clone https://github.com/robbyrussell/oh-my-zsh.git "$HOME/.oh-my-zsh"}
  end
end

task default: :install

desc "Install dotfiles."
task :install do
  install_oh_my_zsh
  switch_to_zsh
  Dir["*"].each do |file|
    source = File.join(Dir.pwd, file)
    basename = File.basename(source)
    next if DO_NOT_SYMLINK.include?(basename)

    target = File.expand_path("~/.#{basename}")

    if File.symlink?(target)
      symlink_to = File.readlink(target)
      info_rm "Removing symlink #{target} --> #{symlink_to}" if symlink_to != source
      FileUtils.rm(target)
    elsif File.exist?(target)
      error "#{target} exists. Will not automatically overwrite a non-symlink. Overwrite (y/n)?"
      print "? "
      if STDIN.gets.match(/^y/i)
        info_rm "Removing #{target}."
        FileUtils.rm_rf(target)
      else
        next
      end
    end

    FileUtils.ln_s(source, target)
    info "Creating symlink: #{target} --> #{source}"
  end

  system "git submodule update --init"
  system "cp -R ~/.dotfiles/oh-my-zsh-custom/* ~/.oh-my-zsh/"
  system "cp -R ~/.dotfiles/nvim/* ~/.config/"

  # herdr keeps runtime state in ~/.config/herdr, so only link its config file.
  FileUtils.mkdir_p(File.expand_path("~/.config/herdr"))
  FileUtils.ln_sf(File.join(Dir.pwd, "herdr.toml"), File.expand_path("~/.config/herdr/config.toml"))
  info "Creating symlink: ~/.config/herdr/config.toml --> herdr.toml"
end

desc "Update git submodules."
task :update_subs do
  system("git submodule update --remote")
end
