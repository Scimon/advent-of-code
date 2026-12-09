use lib '../../lib';
use Grid;
use Point;
#use Direction;
enum Direction is export <Up Down Left Right>;

constant TRACE-COSTS = { '|' => 2, '-' => 3, 'F' => 5, '7' => 7 , 'L' => 11, 'J' => 13 , '.' => 0, '#' => 0 };
subset TraceChar of Str where { TRACE-COSTS{$^c}:exists };

class Trace does Point {
    has TraceChar $.val;

    method Str { $!val; }
    method gist { "{$!x}x{$!y} => $!val" }

    method cost { 
        my $cost = TRACE-COSTS{$!val} * (1 + $!y + ($!x * 1000));  
        $cost 
    }

    my regex T-ABOVE { <[|F7]> };
    my regex ABOVE { '.'|<&T-ABOVE> };
    my regex T-BELOW { <[|LJ]> };
    my regex BELOW { '.'|<&T-BELOW> };
    my regex T-LEFT { <[-FL]> };
    my regex LEFT { '.'|<&T-LEFT> };
    my regex T-RIGHT { <[-7J]> };
    my regex RIGHT { '.'|<&T-RIGHT> };
    my regex X-ABOVE { '#'|<[LJ-]> };
    my regex X-BELOW { '#'|<[-F7]> };
    my regex X-LEFT { '#'|<[|7J]> };
    my regex X-RIGHT { '#'|<[|FL]> };

    multi method solve(Str $ where * ~~ /^ <&X-LEFT> <&X-ABOVE> <&RIGHT>  <&BELOW>  $/) { $!val = 'F' }
    multi method solve(Str $ where * ~~ /^ <&LEFT>  <&X-ABOVE> <&RIGHT>  <&X-BELOW> $/) { $!val = '-' }
    multi method solve(Str $ where * ~~ /^ <&LEFT>  <&X-ABOVE> <&X-RIGHT> <&BELOW>  $/) { $!val = '7' }
    multi method solve(Str $ where * ~~ /^ <&X-LEFT> <&ABOVE>  <&X-RIGHT> <&BELOW>  $/) { $!val = '|' }
    multi method solve(Str $ where * ~~ /^ <&X-LEFT> <&ABOVE>  <&RIGHT>  <&X-BELOW> $/) { $!val = 'L' }
    multi method solve(Str $ where * ~~ /^ <&LEFT>  <&ABOVE>  <&X-RIGHT> <&X-BELOW> $/) { $!val = 'J' }

    multi method solve(Str $ where * ~~ /^ . . <&T-RIGHT>  <&T-BELOW>  $/) { $!val = 'F' }
    multi method solve(Str $ where * ~~ /^ <&T-LEFT>  . <&T-RIGHT>  . $/) { $!val = '-' }
    multi method solve(Str $ where * ~~ /^ <&T-LEFT>  . . <&T-BELOW>  $/) { $!val = '7' }
    multi method solve(Str $ where * ~~ /^ . <&T-ABOVE> . <&T-BELOW>  $/) { $!val = '|' }
    multi method solve(Str $ where * ~~ /^ . <&T-ABOVE>  <&T-RIGHT>  . $/) { $!val = 'L' }
    multi method solve(Str $ where * ~~ /^ <&T-LEFT>  <&T-ABOVE>  . . $/) { $!val = 'J' }

    multi method solve(Str $) {  }

    my regex N-LEFT { '.'|<&X-LEFT> };
    my regex N-RIGHT { '.'|<&X-RIGHT> };
    my regex N-ABOVE { '.'|<&X-ABOVE> };
    my regex N-BELOW { '.'|<&X-BELOW> };

    method possible(Str $surround) {
        my @possible = [];
        given $surround {
            when / <&N-LEFT> <&N-ABOVE> <&RIGHT>   <&BELOW> / { @possible.push('F'); proceed; }
            when / <&LEFT>   <&N-ABOVE> <&RIGHT>   <&N-BELOW> / { @possible.push('-'); proceed; }
            when / <&LEFT>   <&N-ABOVE> <&N-RIGHT> <&BELOW> / { @possible.push('7'); proceed; }
            when / <&N-LEFT> <&ABOVE>   <&N-RIGHT> <&BELOW> / { @possible.push('|'); proceed; }
            when / <&N-LEFT> <&ABOVE>   <&RIGHT>   <&N-BELOW> / { @possible.push('L'); proceed; }
            when / <&LEFT>   <&ABOVE>   <&N-RIGHT> <&N-BELOW> / { @possible.push('J'); proceed; }
        }
        return @possible;
    }

    method next-point(Direction $d) {
        given $!val {
            when 'F' {
                given $d {
                    when Up   { return { x => $!x+1, y => $!y, d => Right } }
                    when Left { return { x => $!x, y => $!y+1, d => Down } }
                    default   { return Nil }
                }
            }
            when '-' {
                given $d {
                    when Left  { return { x => $!x-1, y => $!y, d => Left } }
                    when Right { return { x => $!x+1, y => $!y, d => Right } }
                    default    { return Nil }
                }
            }
            when '7' {
                given $d {
                    when Up    { return { x => $!x-1, y => $!y, d => Left } }
                    when Right { return { x => $!x, y => $!y+1, d => Down } }
                    default    { return Nil }
                }
            }
            when '|' {
                given $d {
                    when Up   { return { x => $!x, y => $!y-1, d => Up } }
                    when Down { return { x => $!x, y => $!y+1, d => Down } }
                    default   { return Nil }
                }
            }
            when 'L' {
                given $d {
                    when Down { return { x => $!x+1, y => $!y, d => Right } }
                    when Left { return { x => $!x, y => $!y-1, d => Up } }
                    default   { return Nil }
                }
            }
            when 'J' {
                given $d {
                    when Down  { return { x => $!x-1, y => $!y, d => Left } }
                    when Right { return { x => $!x, y => $!y-1, d => Up } }
                    default    { return Nil }
                }
            }
            default { return Nil }
        }
    }
    
}

class Board does Grid[Trace] {

    method total-cost {
        [+] self.all-points.map(*.cost);
    }

    method surround(Point $p) {
        ( [-1,0], [0,-1], [1,0],[0,1] ).map( -> $d {
            if ( self.in-bounds(x => $p.x + $d[0], y => $p.y + $d[1]) ) {
                self.point-at(x => $p.x + $d[0], y => $p.y + $d[1]).val;
            } else {
                '#';
            }
        }).join('');
    }

    method solve-round() {
        my $changed = False;
        for self.all-points -> $p {
            my $v = $p.val;
            next unless $v eq '.';
            $p.solve(self.surround($p));
            $changed = True if $p.val ne $v;
        }
        return $changed;
    }

    method solve() {
        my $changed = True;
        while $changed {
            $changed = self.solve-round();
        }
        return self;
    }

    method trace-count() {
        self.all-points.grep({ $_.val ne '#' }).elems;
    }

    method loop-start() {
        self.all-points.grep({ $_.val ne '#' }).first;
    }

    method loop-check() {
        my $start = self.loop-start;
        my $direction = do given $start.val {
            when '-' { Right }
            when '|' { Up }
            when 'L' { Right }
            when 'J' { Left }
            when 'F' { Up }
            when '7' { Up }
            default { Nil }
        }
        return False unless defined $start;
        return False unless defined $direction;
        my $current = $start;
        my $count = 0;
        repeat {
            my $move = $current.next-point($direction);
            return False unless defined $move;
            return False unless self.in-bounds(x => $move<x>, y => $move<y>);
            $current = self.point-at(x => $move.<x>, y => $move.<y>);
            $direction = $move<d>;
            $count++;
        } while ( $current && $current !~~ $start );
        return $count == self.trace-count();
    }

    method least-possible() {
        (self
          .all-points
          .grep({ $_.val eq '.' })
          .map({ my $pos = $_.possible(self.surround($_)); %( p => $_, pos => $pos, c => $pos.elems ) })
          .sort({ $^a<c> <=> $^b<c> })
          .first)<p>;
    }
}

multi sub MAIN('TEST') {
    use Test;
    my $cost-base = Board.new(lines => ['...','.#.','...']);
    my $cost-test = Board.new(lines => 'cost-example-50104'.IO.lines);
    my $example1 = Board.new(lines => 'example-1'.IO.lines);
    my $example1complete = Board.new(lines => 'example-1-complete-290521'.IO.lines);
    my $example2 = Board.new(lines => 'example-2'.IO.lines);
    my $example2complete = Board.new(lines => 'example-2-complete-1853455'.IO.lines);

    is $cost-base.trace-count, 8;

    is $cost-test.total-cost, 50104;
    is $cost-test.surround($cost-test.point-at(0,0)), '##-|';
    is $cost-test.surround($cost-test.point-at(1,1)), '|-|-';
    is $example1complete.total-cost, 290521;
    is $example2complete.total-cost, 1853455;
   
    is $cost-base.total-cost, 0;
    is $cost-base.clone().solve().gist, $cost-test.gist;

    is $example1.clone().solve().gist, $example1complete.gist;
    is $example2.clone().solve().gist, $example2complete.gist;

    is $cost-test.point-at(0,0).val, 'F';
    is $cost-test.point-at(0,0).next-point(Left), { x => 0, y => 1, d => Down };
    is $cost-test.point-at(0,0).next-point(Up), { x => 1, y => 0, d => Right };
    is $cost-test.point-at(0,0).next-point(Right), Nil;
    is $cost-test.point-at(0,0).next-point(Down), Nil;

    is $cost-test.loop-start, $cost-test.point-at(0,0);
    is $cost-test.loop-check, True;
    is $cost-base.loop-check, False;

    is $example1.clone().solve().loop-check, False;

    is $example1.point-at(0,0).possible($example1.surround($example1.point-at(0,0))), ['F'];
    is $example1.point-at(1,1).possible($example1.surround($example1.point-at(1,1))), ['F','-','7','|','L','J'];

    is $example1complete.point-at(1,1).possible($example1complete.surround($example1complete.point-at(1,1))), ['-', '7'];

    done-testing;
}

multi sub MAIN(1) {
    Board.new(lines => 'input'.IO.lines).solve().total-cost().say;
}

multi sub MAIN(2, $file) {
    my $board = Board.new(lines => $file.IO.lines);
    $board.solve();
    $board.loop-check.say;
    my $l = $board.least-possible();
    $l.say;
    $l.possible($board.surround($l)).say;
    
}