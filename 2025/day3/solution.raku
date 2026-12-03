multi sub MAIN('TEST') {
    use Test;
    is max-two("31425"), 45;
    is max-two("123"), 23;
    is max-two("555"), 55;
    is max-two("1132"), 32;
    is max-two("81912"), 92;
    is max-n(12, "9876543211111111"), "987654321111";
    is max-n(12, "234234234234278"), "434234234278";
    done-testing;
}


multi sub MAIN(1, $input) {
    say [+] $input.IO.lines.map({ max-two($_).join.Int })
}

multi sub MAIN(2, $input) {
    say [+] $input.IO.lines.map({ max-n(12, $_).join.Int });
}

sub max-two($switches) {
    max-n(2, $switches);
}

multi sub max-n(0, $) {''}

multi sub max-n($count, $switches) {
    my $len = $switches.codes;
    for 9...1 -> $digit {
        my $pos = $switches.index($digit);
        next unless defined $pos;
        if $len - $pos >= $count {
            return $digit ~ max-n($count - 1, $switches.substr($pos+1..*));
        }
    }
}