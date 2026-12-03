use lib '../../lib';
use Point;
use Grid;


class Tree does Point {
    has Str $.val;
    method Str() { $.val }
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
}

multi sub MAIN('TEST') {
    use Test;
    my %tests = { 
 '#...#
.....
.....
.....
#...#' => 1,
 '#.###
.##.#
##.##
.#.#.
.##.#' => 1,
 '#..#
.##.
.##.
#..#' => 2,
 '.##..
.##.#
.....
#.##.
..##.' => 2,
 '#.#.#
.....
#.#.#
.....
#.#.#' => 5,
 '#####
#####
#####
#####
#####' => 30,
    };

    for %tests.kv -> $input, $expected {
        my $grid = TreeGrid.new(lines => $input.lines);
        my $count = $grid.square-count;
        is $count, $expected, "Testing input:{$input.split("\n").join('')} for $expected got $count";
    }

    done-testing;
}

multi sub MAIN(1, $input ) {
    TreeGrid.new(lines => $input.IO.lines).square-count.say;
}