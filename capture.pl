use strict;
use warnings;
# Relay immediately. Keep at most 1 MiB, with no persistent command log.
my $dest = shift;
binmode STDIN;
binmode STDOUT;
$| = 1;
my $limit = 1024 * 1024;
my $saved = '';
my $truncated = 0;
while (sysread(STDIN, my $chunk, 32768)) {
    print STDOUT $chunk;
    my $remaining = $limit - length($saved);
    $truncated = 1 if length($chunk) > $remaining;
    $saved .= substr($chunk, 0, $remaining) if $remaining;
}
umask 0077;
open my $out, '>', "$dest.part" or exit;
binmode $out;
print $out $saved;
print $out "\n[truncated at 1 MiB]\n" if $truncated;
close $out and rename "$dest.part", $dest;
