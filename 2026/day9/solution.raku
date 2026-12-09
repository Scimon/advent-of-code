use lib '../../lib';
use Grid;
use Point;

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
}

multi sub MAIN('TEST') {
    use Test;
    my $cost-base = Board.new(lines => ['...','.#.','...']);
    my $cost-test = Board.new(lines => 'cost-example-50104'.IO.lines);
    my $example1 = Board.new(lines => 'example-1'.IO.lines);
    my $example1complete = Board.new(lines => 'example-1-complete-290521'.IO.lines);
    my $example2 = Board.new(lines => 'example-2'.IO.lines);
    my $example2complete = Board.new(lines => 'example-2-complete-1853455'.IO.lines);

    is $cost-test.total-cost, 50104;
    is $cost-test.surround($cost-test.point-at(0,0)), '##-|';
    is $cost-test.surround($cost-test.point-at(1,1)), '|-|-';
    is $example1complete.total-cost, 290521;
    is $example2complete.total-cost, 1853455;
   
    is $cost-base.total-cost, 0;
    is $cost-base.solve().gist, $cost-test.gist;

    is $example1.solve().gist, $example1complete.gist;
    is $example2.solve().gist, $example2complete.gist;

    done-testing;
}

multi sub MAIN(1) {
    Board.new(lines => 'input'.IO.lines).solve().total-cost().say;
}