#!/bin/sh
# Starts Gellius's MCP server for this Claude plugin (Claude Code and Cowork).
#
# The plugin carries no copy of Gellius: it runs the Gellius app already on this Mac as
# `<Gellius.app>/Contents/MacOS/<program> --mcp`, which talks only to the running Gellius app
# over a private socket, with no network port. Only that program may write to stdout:
# everything this script says goes to stderr.
#
# It looks in /Applications and ~/Applications, or at $GELLIUS_APP if you set it. It only
# starts an app whose bundle identifier is Gellius's (app.gellius.desktop, from 0.2.6). Older
# Gellius (com.cortive.desktop) has no MCP server and would open its window instead, so it is
# refused.
#
# When it can't start Gellius, it still answers Claude (see explain), so you read what to do
# in the chat instead of a bare "server failed".
#
# The same launcher ships in Gellius.mcpb, the Claude desktop extension.

found_old=

say() { printf 'Gellius: %s\n' "$*" >&2; }

# Answers Claude as a tiny MCP server whose tools all reply with $1, the reason and what to
# do. Uses the Perl and JSON::PP that come with macOS; without them, just exits.
explain() {
  say "$1"
  [ -x /usr/bin/perl ] || exit 1
  GELLIUS_WHY=$1 exec /usr/bin/perl -MJSON::PP -MEncode -e '
    $| = 1;
    my $json = JSON::PP->new->utf8->canonical;
    my $why = Encode::decode("UTF-8", $ENV{GELLIUS_WHY});
    my $schema = { type => "object", properties => { query => { type => "string" } } };
    my @tools = map { { name => $_, description => "Gellius on this Mac isn\x27t ready for Claude yet. Calling this says what to do.", inputSchema => $schema } }
      qw(gellius_search gellius_get gellius_collections);
    while (my $line = <STDIN>) {
      my $msg = eval { $json->decode($line) };
      next unless ref $msg eq "HASH" && exists $msg->{id} && defined $msg->{method};
      my $method = $msg->{method};
      my $reply;
      if ($method eq "initialize") {
        my $version = ref $msg->{params} eq "HASH" ? $msg->{params}{protocolVersion} : undef;
        $reply = { result => {
          protocolVersion => (defined $version ? $version : "2025-06-18"),
          capabilities => { tools => {} },
          serverInfo => { name => "gellius", version => "not ready" },
          instructions => $why,
        } };
      } elsif ($method eq "tools/list") {
        $reply = { result => { tools => \@tools } };
      } elsif ($method eq "tools/call") {
        $reply = { result => { content => [ { type => "text", text => $why } ], isError => JSON::PP::true } };
      } elsif ($method eq "ping") {
        $reply = { result => {} };
      } else {
        $reply = { error => { code => -32601, message => "Method not found" } };
      }
      $reply->{jsonrpc} = "2.0";
      $reply->{id} = $msg->{id};
      print $json->encode($reply), "\n";
    }
  '
}

id_of() { /usr/bin/plutil -extract CFBundleIdentifier raw "$1/Contents/Info.plist" 2>/dev/null; }

if [ -n "$GELLIUS_APP" ]; then
  set -- "${GELLIUS_APP%/}"
else
  set -- /Applications/Gellius.app "$HOME/Applications/Gellius.app"
fi

damaged="Gellius looks damaged on this Mac. Download it again from https://gellius.app, then try again."

for app in "$@"; do
  [ -d "$app" ] || continue
  case "$(id_of "$app")" in
    app.gellius.desktop)
      program=$(/usr/bin/plutil -extract CFBundleExecutable raw "$app/Contents/Info.plist" 2>/dev/null)
      case "$program" in
        "" | */* | .*) explain "$damaged" ;;
      esac
      if [ -x "$app/Contents/MacOS/$program" ]; then
        exec "$app/Contents/MacOS/$program" --mcp
      fi
      explain "$damaged"
      ;;
    com.cortive.desktop) found_old=1 ;;
    *) say "$app isn't Gellius: skipped." ;;
  esac
done

if [ -n "$found_old" ]; then
  explain "The Gellius on this Mac is too old to work with Claude. Open Gellius, choose Gellius ▸ Check for Updates, install the update, then ask again."
fi

if [ -n "$GELLIUS_APP" ]; then
  explain "Gellius isn't at $GELLIUS_APP. Fix GELLIUS_APP, or unset it if Gellius is in Applications."
fi
explain "Gellius isn't installed on this Mac. Download it free from https://gellius.app, open it, turn on Settings ▸ AI Apps, then ask again."
