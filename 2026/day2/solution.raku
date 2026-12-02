#| Runs test suite for distance-travelled function
multi sub MAIN('TEST') {
    use Test;
    is distance-travelled('obbvb'), 16;
    is distance-travelled('roygbv'), 11;
    is distance-travelled('vbgyor'), 30;
    is distance-travelled('vvvvvv'), 35;

    is longest-route('rybryb'), 'rrbbyy';
    is distance-travelled(longest-route('rybryb')), 32;
    is longest-route('vrvbvg'), 'rvvvbg';
    is distance-travelled(longest-route('vrvbvg')), 33;
    is distance-travelled(longest-route('groovyyoyo')), 55;
    is distance-travelled(longest-route('roygbvroygbvroygbv')), 103;

    is travel('r','o'), 1;
    is travel('r','y'), 2;
    is travel('r','g'), 3;
    is travel('r','b'), 4;
    is travel('r','v'), 5;
    is travel('r','r'), 6;
    is travel('o','r'), 5;
    is travel('o','y'), 1;
    is travel('o','g'), 2;
    is travel('o','b'), 3;
    is travel('o','v'), 4;
    is travel('o','o'), 6;
    done-testing;
}

multi sub longest-route(Str $input) {
    my %sorter = { r => 6, o => 1, y => 2, g => 3, b => 4, v => 5 };
    "r{$input}".comb.sort( { %sorter{$^b} <=> %sorter{$^a} } )[1..*].join;
}

multi sub MAIN(1, $input) { distance-travelled($input.IO.slurp.chomp).say}
multi sub MAIN(2, $input) { distance-travelled(longest-route($input.IO.slurp.chomp)).say }

multi sub travel('r','r') { 6 }
multi sub travel('r','o') { 1 }
multi sub travel('r','y') { 2 }
multi sub travel('r','g') { 3 }
multi sub travel('r','b') { 4 }
multi sub travel('r','v') { 5 }

multi sub travel('o','r') { 5 }
multi sub travel('o','o') { 6 }
multi sub travel('o','y') { 1 }
multi sub travel('o','g') { 2 }
multi sub travel('o','b') { 3 }
multi sub travel('o','v') { 4 }

multi sub travel('y','r') { 4 }
multi sub travel('y','o') { 5 }
multi sub travel('y','y') { 6 }
multi sub travel('y','g') { 1 }
multi sub travel('y','b') { 2 }
multi sub travel('y','v') { 3 }

multi sub travel('g','r') { 3 }
multi sub travel('g','o') { 4 }
multi sub travel('g','y') { 5 }
multi sub travel('g','g') { 6 }
multi sub travel('g','b') { 1 }
multi sub travel('g','v') { 2 }

multi sub travel('b','r') { 2 }
multi sub travel('b','o') { 3 }
multi sub travel('b','y') { 4 }
multi sub travel('b','g') { 5 }
multi sub travel('b','b') { 6 }
multi sub travel('b','v') { 1 }

multi sub travel('v','r') { 1 }
multi sub travel('v','o') { 2 }
multi sub travel('v','y') { 3 }
multi sub travel('v','g') { 4 }
multi sub travel('v','b') { 5 }
multi sub travel('v','v') { 6 }

sub distance-travelled(Str $input) {
    [+] "r{$input}".comb.rotor(2 => -1).map( -> $pair { travel($pair[0], $pair[1]) } );
}