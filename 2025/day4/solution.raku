use lib '../../lib';
use Grid;
use Point;

class Roll does Point {
    has Str $.val;
    method Str { $.val }
}

class Warehouse does Grid[Roll] {
    
}

multi sub MAIN(1, $input){
    my $warehouse = Warehouse.new( lines => $input.IO.lines );
    my $count = 0;
    for $warehouse.all-points -> $point {
        next if $point.val !~~ '@';
        if $warehouse.all-adjacent($point).grep({ $_.val ~~ '@' }).elems < 4 {
            $count++;
        }
    }
    say $count;
}

multi sub MAIN(2, $input) {
    my $warehouse = Warehouse.new( lines => $input.IO.lines );
    my $count = 0;
    my $removed = 0;
    repeat {
        my $new = $warehouse.clone;
        $removed = 0;
        for $warehouse.all-points -> $point {
            next if $point.val !~~ '@';
            if $warehouse.all-adjacent($point).grep({ $_.val ~~ '@' }).elems < 4 {
                $new.add-point(Roll.new( x => $point.x, y => $point.y, val => '.' ));
                $removed++;
            }
        }
        $count += $removed;
        $warehouse = $new;
    } while $removed > 0;
    say $count;
}