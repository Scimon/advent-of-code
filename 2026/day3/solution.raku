use lib '../../lib';
use Point;
use Grid;


class Tree does Point {
    has Str $.val;
    method Str() { $.val }
    method gist() { {"{$.x}X{$.y}:{$.val}"} }
}

class TreeGrid does Grid[Tree] {
    method square-count() { 
        my $count = 0;
        for $!min-x..$!max-x-1 -> $x {
            for $!min-y..$!max-y-1 -> $y {
                if $.point-at($x, $y) eq '#' {
                    my $range-x = $!max-x - $x;
                    my $range-y = $!max-y - $y;
                    my $range = $range-x < $range-y ?? $range-x !! $range-y;
                    for 1..$range -> $i {
                        if $.point-at($x + $i, $y) eq '#' && 
                           $.point-at($x, $y + $i) eq '#' && 
                           $.point-at($x + $i, $y + $i) eq '#' {
                            $count++;
                        }
                    }
                }
            }
        }
        return $count;
    }

    method rot-square-count() {
        my $count = 0;
        for $!min-x..$!max-x-1 -> $x {
            for $!min-y..$!max-y-1 -> $y {
                if $.point-at($x, $y) eq '#' {
                    my $range-x = $!max-x - $x;
                    my $range-y = $!max-y - $y;
                    my $range = $range-x < $range-y ?? $range-y !! $range-x;
                    for 1..$range -> $i {
                        for 0..$range -> $j {
                            if $.in-bounds(x => $x+$i   , y => $y+$j) &&
                               $.in-bounds(x => $x+$i-$j, y => $y+$j+$i) &&
                               $.in-bounds(x => $x-$j   , y => $y+$i) {
                                if $.point-at($x + $i     , $y + $j) eq '#' && 
                                   $.point-at($x + $i - $j, $y + $j + $i) eq '#' && 
                                   $.point-at($x - $j     , $y + $i) eq '#' {
                                    $count++;
                                }   
                            }
                        }
                    }
                }
            }
        }
        return $count;

    }
}

multi sub MAIN('TEST') {
    use Test;
    my %tests = { 
        "#...#\n.....\n.....\n.....\n#...#" => 1,
        "#.###\n.##.#\n##.##\n.#.#.\n.##.#" => 1,
        "#..#\n.##.\n.##.\n#..#" => 2,
        ".##..\n.##.#\n.....\n#.##.\n..##." => 2,
        "#.#.#\n.....\n#.#.#\n.....\n#.#.#" => 5,
        "#####\n#####\n#####\n#####\n#####" => 30,
    };

    for %tests.kv -> $input, $expected {
        my $grid = TreeGrid.new(lines => $input.lines);
        my $count = $grid.square-count;
     #   is $count, $expected, "Testing input:{$input.split("\n").join(',')} for $expected got $count";
    }

    my %rot-tests = {
        "#...#\n.....\n.....\n.....\n#...#" => 1,
        ".#...\n....#\n.....\n#....\n...#." => 1,
        "..#..\n.....\n#...#\n.....\n..#.." => 1,
        "....#..\n.......\n#......\n.......\n......#\n.......\n..#...." => 1,
        "#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#" => 6,
       "..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#.." => 6,
        "#.###\n.##.#\n##.##\n.#.#.\n.##.#" => 5,
        "#######\n#######\n#######\n#######\n#######\n#######\n#######" => 196
    };

    for %rot-tests.kv -> $input, $expected {
        my $grid = TreeGrid.new(lines => $input.lines);
        my $count = $grid.rot-square-count;
        is $count, $expected, "Testing input:{$input.split("\n").join(',')} for $expected got $count";
    }

    done-testing;
}

multi sub MAIN(1, $input ) {
    TreeGrid.new(lines => $input.IO.lines).square-count.say;
}

multi sub MAIN(2, $input ) {
    TreeGrid.new(lines => $input.IO.lines).rot-square-count.say;
}
