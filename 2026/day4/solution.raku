multi sub MAIN('TEST') {
    use Test;
    is shortest('rgbrgbrgbr'), 'rgb';
    is shortest('?rv'), 'vr';
    is shortest('o??v???y'), 'o?yv?';
    is shortest('??bg?v??'), '?vbg';
    is shortest('??b?????'), 'b';
    is shortest('???'), '?';
    is shortest('roygbv'), 'roygbv';
    done-testing;
}

multi sub MAIN(1) {
    say [+] 'input'.IO.lines.map({ shortest($_).codes });
}
multi sub MAIN(2) {
    say shortest('input'.IO.lines.join('')).codes;
}

sub shortest(Str $s) {
    my @list = $s.comb;

    LENGTHS: for 1..$s.codes-1 -> $len {
        my @list = $s.comb;
        my @possibles = @list.rotor($len, :partial);
        my $check = shift @possibles;

        for @possibles -> $p {
            for 0..^$p.elems -> $i {
                given @$check[$i] {
                    when '?' {
                        if @$p[$i] ne '?' {
                            @$check[$i] = $p[$i];
                        }
                        succeed;
                    }
                    when @$p[$i] {
                        succeed;
                    }
                    default {
                        if @$p[$i] ne '?' {
                            next LENGTHS;
                        }
                    }
                }
            } 
        }
        return @$check.join;
    }
    return $s;
}