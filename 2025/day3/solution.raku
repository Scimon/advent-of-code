multi sub MAIN('TEST') {
    use Test;
    is max-two((3,1,4,2,5)), (4,5);
    is max-two((1,2,3)), (2,3);
    is max-two((5,5,5)), (5,5);
    is max-two((1,1,3,2)), (3,2);
    is max-two((8,1,9,1,2)), (9,2);
    is max-n(12, (9,8,7,6,5,4,3,2,1,1,1,1,1,1,1)), (9,8,7,6,5,4,3,2,1,1,1,1);
    is max-n(12, 234234234234278.comb), 434234234278.comb;
    done-testing;
}


multi sub MAIN(1, $input) {
    say [+] $input.IO.lines.map({ max-two($_.comb).join.Int })
}

multi sub MAIN(2, $input) {
    say [+] $input.IO.lines.map({ max-n(12, $_.comb).join.Int });
}

sub max-two(@values) {
    max-n(2, @values);
}

sub max-n($count, @values) {
    my $max = 0;
    for @values.combinations($count) -> @l {
        my $val = ([~] @l).Int;
        $max = $val if $val > $max;
    }
    return $max.comb;
}