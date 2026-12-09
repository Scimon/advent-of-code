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
}

class Board does Grid[Trace] {

    method total-cost {
        [+] self.all-points.map(*.cost);
    }
}

multi sub MAIN('TEST') {
    use Test;
    my $cost-test = Board.new(lines => 'cost-example-50104'.IO.lines);
    my $example1 = Board.new(lines => 'example-1'.IO.lines);
    my $example1complete = Board.new(lines => 'example-1-complete-290521'.IO.lines);
    my $example2 = Board.new(lines => 'example-2'.IO.lines);
    my $example2complete = Board.new(lines => 'example-2-complete-1853455'.IO.lines);

    is $cost-test.total-cost, 50104;
    is $example1complete.total-cost, 290521;
    is $example2complete.total-cost, 1853455;

   
    done-testing;
}