my %*SUB-MAIN-OPTS = :named-anywhere;

multi sub MAIN($input, :v(:$verbose) = False) {
    my $zero-count = 0;
    my $total-zero-count = 0;
    my $value = 50;
    for $input.IO.lines -> $rot {
        my $dir = $rot.comb(/\D/)[0];
        my $distance = $rot.comb(/\d+/)[0];
        
        say "$value $total-zero-count: Direction: $dir, Distance: $distance" if $verbose;
        my $mod = $dir eq 'L' ?? -1 !! 1;
        while $distance > 0 {
            $value += $mod;
            $distance--;
            if $value == -1 { $value = 99; }
            if $value == 100 { $value = 0; }
            if $value == 0 { $total-zero-count++; }
        }  
        say "$value $total-zero-count" if $verbose;
        $zero-count++ if $value == 0;
    }
    say $zero-count;
    say $total-zero-count;
}
