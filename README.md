# Capistrano Cloudwatch [![CI](https://github.com/OLIOEX/capistrano-ssh-authorized-keys-github/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/OLIOEX/capistrano-ssh-authorized-keys-github/actions/workflows/ci.yml) [![Gem Version](https://badge.fury.io/rb/capistrano-ssh-authorized-keys-github.svg)](http://badge.fury.io/rb/capistrano-ssh-authorized-keys-github)

Sync organisation SSH public keys to server `authorized_keys` file so they are able to SSH into OS - for [Capistrano v3](https://github.com/capistrano/capistrano).

Note: The authorized keys file is generated locally before being uploaded to the server(s).

## Installation

Add this line to your application's Gemfile:

    gem 'capistrano-ssh-authorized-keys-github', require: false

And then execute:

    $ bundle

Or install it yourself as:

    $ gem install capistrano-ssh-authorized-keys-github

## Usage

Require the gem in your `Capfile`:

    require 'capistrano/ssh-authorized-keys-github'

And then set the variables in `config/deploy.rb`:

    set :github_org, 'olioex'
    # ...or... (takes priority)
    set :github_orgs, ['olioex', 'github']
    # Optional for Github rate limits (oauth application)
    set :github_app_id, '12345'
    set :github_app_secret, 'abcdef'
    # Optional: what to do when one member's keys cannot be downloaded
    # :log (default) warns and skips that member; :fail aborts the sync
    set :github_key_fetch_failure, :log

The task will run automatically on successful deploy. Alternatively, you can notify of a deploy starting manually by using:

    bundle exec cap production security:sync_ssh_keys

### Notes

Users in your organisation will need to have their membership public in order for SSH public keys to be sync'd to the server.

By default, if a member's keys cannot be downloaded (an error response, or a network failure), the failure is logged as a warning for that member, their keys are left out of `authorized_keys`, and the sync carries on with everyone else. A summary of the skipped members is logged at the end. The task still fails if the organisation or its member list cannot be fetched, or if no keys at all were downloaded, so a bad run never replaces the file with an empty one. Set `github_key_fetch_failure` to `:fail` to abort the whole sync on the first member whose keys cannot be downloaded instead.

Github rate limits aren't currently respected. They are limited to 60 per hour. if you have a large number of users and are doing regular syncing from an IP address then you will be rate limited.

## Releasing

Releases are cut from the GitHub Releases UI. Create a release against the head of `main`, with a tag of the form `vMAJOR.MINOR.PATCH` (or `vMAJOR.MINOR.PATCH.PRE`, for example `v1.3.0.rc1`). The `Publish GEM` workflow then:

1. writes the tag's version into the gemspec and, if it changed, commits that to `main` and moves the tag onto the commit, and
2. publishes the gem to RubyGems through trusted publishing.

## Copyright

Copyright (c) 2022 OLIO Exchange Ltd. See LICENSE.txt for further details.