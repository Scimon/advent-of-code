multi sub MAIN('TEST') {
    use Test;
    is get-buttons('[9] [oct] [*9] [/9] [1->2] [bksp]'), ['9', 'oct', '*9', '/9', '1->2', 'bksp'];
    is do-button('9', 0), 9;
    is do-button('9', 9), 99;

    is do-button('*9', 0), 0;
    is do-button('*9', 1), 9;
    is do-button('*9', 2), 18;

    is do-button('/9', 0), 0;
    is do-button('/9', 9), 1;
    is do-button('/9', 18), 2;
    is do-button('/9', 10), 1;

    is do-button('1->2', 0), 0;
    is do-button('1->2', 1), 2;
    is do-button('1->2', 2), 2;
    is do-button('1->2', 11), 22;
    is do-button('1->2', 12), 22;
    is do-button('1->2', 21), 22;
    is do-button('1->2', 22), 22;
    
    is do-button('oct', 0), 0;
    is do-button('oct', 1), 1;
    is do-button('oct', 123), 173;
    is do-button('oct', 173), 255;

    is do-button('bksp', 0), 0;
    is do-button('bksp', 9), 0;
    is do-button('bksp', 123), 12;
    is do-button('bksp', 12), 1;
    is do-button('bksp', 1), 0;

    is press-buttons('9', 'oct', 'bksp'), 1;
    is press-buttons('9', '/2', '/2'), 2;

    done-testing;
}

sub get-buttons(Str $s) {
    return $s.split(" ").map({ $_ ~~ /\[(.*)\]/; $0.Str });
}

multi sub do-button(Str $val where * ~~ /^ \d $/, Int $current) { $current == 0 ?? $val.Int !! $current * 10 + $val.Int }
multi sub do-button(Str $val where * ~~ /^ \* \d $/, Int $current) { $current * $val.substr(1).Int }
multi sub do-button(Str $val where * ~~ /^ \/ \d $/, Int $current) { $current div $val.substr(1).Int }
multi sub do-button('oct', Int $current) { $current.base(8).Int }
multi sub do-button('bksp', Int $current) { $current div 10 }
multi sub do-button(Str $val where * ~~ /^ \d '->' \d $/, Int $current) { 
    my ($from, $to) = $val.match(/^ (\d) '->' (\d) $/).list.map({ $_.Int });
    return $current.Str.trans($from => $to).Int;
}

sub press-buttons(*@buttons, :$start = 0) {
    my $current = $start;
    for @buttons -> $button {
        my $old = $current;
        $current = do-button($button, $current);
        if $current.codes > 4 { $current = $old }
    }
    return $current;
}

multi sub MAIN(1, $input) {
    my @buttons = get-buttons($input.IO.slurp);
    my %results;
    for (|@buttons,|@buttons,|@buttons).combinations(3) -> @combo {
        my $result = press-buttons(|@combo);
        %results{$result} = 1;
        
    }
    say %results;
    say [+] %results.keys;
}

multi sub MAIN(2, $input) {
    my @buttons = get-buttons($input.IO.slurp);
    my %results = {0 => 1};
    my @to-process = (0);
    while @to-process {
        my $current = shift @to-process;
        for @buttons -> $button {
            my $new = press-buttons($button, :start($current));
            if !%results{$new} {
                %results{$new} = 1;
                push @to-process, $new;
            }
        }

    }

    say [+] %results.keys;

}