multi sub MAIN(1, $input) {
    say [+] items($input).race.grep( { invalid($_) } );
}

multi sub MAIN(2, $input) {
    say [+] items($input).race.grep( { really-invalid($_) } );
}

sub items($input) {
    return $input.IO.slurp.chomp.split(',').map(*.split('-')).map({ |(@^a[0].Int..@^a[1].Int) });
}

sub really-invalid($item) {
    return so $item ~~ /^ (\d+) $0+ $/;
}

sub invalid($item) {
    return so $item ~~ /^ (\d+) $0 $/;
}