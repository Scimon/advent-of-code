role Point {
    has Str $.id;
    has Int $.x;
    has Int $.y;
    has Bool $.known = False;
    has @.required-by = [];

    method gist() { $.id ~ " " ~ ($.known ?? "{$!x},{$!y}" !! "unknown ") }

    method update($.x, $.y, %points) {
        $.x = $.x;
        $.y = $.y;
        $.known = True;
        for @.required-by -> $id {
            %points{$id}.required-updated($.id, %points);
        }
    }

    method required-updated($id, %points) {...}
}

class KnownPoint does Point {
    submethod TWEAK() {
        $!known = True;
    }
    method required-updated($id, %points) {
        return;
    }

    method update($.x, $.y, %points) {
        die "KnownPoint cannot be updated";
    }
}

class BetweenPoint does Point {
    has Str $.from1;
    has Str $.from2;

    method required-updated($id, %points) {
        return;
    }

    method gist { if $!known { "{$!x},{$!y}" } else { "Between {$!from1} and {$!from2}" } }
}

class FromPoint does Point {
    has Str $.from;
    has Int $.dx;
    has Int $.dy;

    method required-updated($id, %points) {
        return;
    }

    method gist { if $!known { "{$!x},{$!y}" } else { "{$!dx},{$!dy} from {$!from}" } }
}

sub MAIN($filename) {
    my @rules = $filename.IO.lines.map({ $_.chomp });
    my %points;

    for @rules -> $rule {
        given $rule {
            when /^ $<id>=(\D+) ' is at ' $<x>=(\d+) "," $<y>=(\d+) $/ {
                %points{$<id>.Str} = KnownPoint.new(id => $<id>.Str, x => $<x>.Int, y => $<y>.Int);
            }
            when /^ $<id>=(\D+) " is " $<dx>=(<[-+]> \d+) "," $<dy>=(<[-+]> \d+) " from " $<from>=(\D+) $/ {
                %points{$<id>.Str} = FromPoint.new(id => $<id>.Str, dx => $<dx>.Int, dy => $<dy>.Int, from => $<from>.Str);
            }
            when /^ $<id>=(\D+) " is between " $<from1>=(\D+) " and " $<from2>=(\D+) $/ {
                %points{$<id>.Str} = BetweenPoint.new(id => $<id>.Str, from1 => $<from1>.Str, from2 => $<from2>.Str);
            }
        }
    }

    say %points;
}