class Point { has Int $.x; has Int $.y; method gist() { "{$.x},{$.y}" } }

sub look-for(Str $needle, @rules) {
    my %points;

    while @rules {
        my $rule = @rules.shift;
        given $rule {
            when /^ $<id>=(\D+) ' is at ' $<x>=(\d+) "," $<y>=(\d+) $/ {
                %points{$<id>.Str} = Point.new(x => $<x>.Int, y => $<y>.Int);
            }
            when /^ $<id>=(\D+) " is " $<dx>=(<[-+]> \d+) "," $<dy>=(<[-+]> \d+) " from " $<from>=(\D+) $/ {
                if ( %points{$<from>.Str}:exists ) {
                    my $from = %points{$<from>.Str};
                    my $dx = $<dx>.Str.Int;
                    my $dy = $<dy>.Str.Int;
                    %points{$<id>.Str} = Point.new(x => $from.x + $dx, y => $from.y + $dy);
                } elsif ( %points{$<id>.Str}:exists ) {
                    my $id = %points{$<id>.Str};
                    my $dx = $<dx>.Str.Int;
                    my $dy = $<dy>.Str.Int;
                    %points{$<from>.Str} = Point.new(x => $id.x - $dx, y => $id.y - $dy);
                } else {
                    @rules.push($rule);
                }
            }
            when /^ $<id>=(\D+) " is between " $<from1>=(\D+) " and " $<from2>=(\D+) $/ {
                if ( (%points{$<from1>.Str}:exists) && (%points{$<from2>.Str}:exists) ) {
                    my $from1 = %points{$<from1>.Str};
                    my $from2 = %points{$<from2>.Str};
                    %points{$<id>.Str} = Point.new(x => ($from1.x + $from2.x) div 2, y => ($from1.y + $from2.y) div 2);
                } elsif ( (%points{$<id>.Str}:exists) && (%points{$<from1>.Str}:exists) ) {
                    my $id = %points{$<id>.Str};
                    my $from1 = %points{$<from1>.Str};
                    %points{$<from2>.Str} = Point.new(x => 2 * $id.x - $from1.x, y => 2 * $id.y - $from1.y);
                } elsif ( (%points{$<id>.Str}:exists) && (%points{$<from2>.Str}:exists) ) {
                    my $id = %points{$<id>.Str};
                    my $from2 = %points{$<from2>.Str};
                    %points{$<from1>.Str} = Point.new(x => 2 * $id.x - $from2.x, y => 2 * $id.y - $from2.y);
                } else {
                    @rules.push($rule);
                }
            }
        }
        say @rules.elems;
        last if %points{$needle}:exists;
    }

    say %points{$needle};
}

multi sub MAIN(1, $filename) {
    my @rules = $filename.IO.lines.map({ $_.chomp });
    look-for("SHOVEL", @rules);
}

multi sub MAIN(2, $filename) {
    my @rules = $filename.IO.lines.map({ $_.chomp });
    look-for("X", @rules);
}