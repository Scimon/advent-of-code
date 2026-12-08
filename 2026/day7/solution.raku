class Point { 
    has Int $.x; 
    has Int $.y; 
    method gist() { "{$.x},{$.y}" } 
}

sub look-for(Str $needle, @rules) {
    my %points;
    my %x-y-to-points;
    my %betweens;

    my $top = '';
    while @rules {
        my $rule = @rules.shift;
        last if $top eq $rule;
        $top ||= $rule;
        given $rule {
            when /^ $<id>=(\D+) ' is at ' $<x>=(\d+) "," $<y>=(\d+) $/ {
                %points{$<id>.Str} = Point.new(x => $<x>.Int, y => $<y>.Int);
                %x-y-to-points{"{$<x>.Int},{$<y>.Int}"} //= [];
                %x-y-to-points{"{$<x>.Int},{$<y>.Int}"}.push($<id>.Str);
                $top = '';
            }
            when /^ $<id>=(\D+) " is " $<dx>=(<[-+]> \d+) "," $<dy>=(<[-+]> \d+) " from " $<from>=(\D+) $/ {
                if ( %points{$<from>.Str}:exists ) {
                    my $from = %points{$<from>.Str};
                    my $dx = $<dx>.Str.Int;
                    my $dy = $<dy>.Str.Int;
                    %points{$<id>.Str} = Point.new(x => $from.x + $dx, y => $from.y + $dy);
                    %x-y-to-points{"{$from.x + $dx},{$from.y + $dy}"} //= [];
                    %x-y-to-points{"{$from.x + $dx},{$from.y + $dy}"}.push($<id>.Str);
                    $top = '';
                } elsif ( %points{$<id>.Str}:exists ) {
                    my $id = %points{$<id>.Str};
                    my $dx = $<dx>.Str.Int;
                    my $dy = $<dy>.Str.Int;
                    %points{$<from>.Str} = Point.new(x => $id.x - $dx, y => $id.y - $dy);
                    %x-y-to-points{"{$id.x - $dx},{$id.y - $dy}"} //= [];
                    %x-y-to-points{"{$id.x - $dx},{$id.y - $dy}"}.push($<from>.Str);
                    $top = '';
                } else {
                    @rules.push($rule);
                }
            }
            when /^ $<id>=(\D+) " is between " $<from1>=(\D+) " and " $<from2>=(\D+) $/ {
                %betweens{"{$<from1>.Str},{$<from2>.Str}"} //= [];
                %betweens{"{$<from1>.Str},{$<from2>.Str}"}.push($<id>.Str);
                %betweens{"{$<from2>.Str},{$<from1>.Str}"} //= [];
                %betweens{"{$<from2>.Str},{$<from1>.Str}"}.push($<id>.Str);
                if ( (%points{$<from1>.Str}:exists) && (%points{$<from2>.Str}:exists) ) {
                    my $from1 = %points{$<from1>.Str};
                    my $from2 = %points{$<from2>.Str};
                    %points{$<id>.Str} = Point.new(x => ($from1.x + $from2.x) div 2, y => ($from1.y + $from2.y) div 2);
                    %x-y-to-points{"{($from1.x + $from2.x) div 2},{($from1.y + $from2.y) div 2}"} //= [];
                    %x-y-to-points{"{($from1.x + $from2.x) div 2},{($from1.y + $from2.y) div 2}"}.push($<id>.Str);
                    $top = '';
                } elsif ( (%points{$<id>.Str}:exists) && (%points{$<from1>.Str}:exists) ) {
                    my $id = %points{$<id>.Str};
                    my $from1 = %points{$<from1>.Str};
                    %points{$<from2>.Str} = Point.new(x => 2 * $id.x - $from1.x, y => 2 * $id.y - $from1.y);
                    %x-y-to-points{"{2 * $id.x - $from1.x},{2 * $id.y - $from1.y}"} //= [];
                    %x-y-to-points{"{2 * $id.x - $from1.x},{2 * $id.y - $from1.y}"}.push($<from2>.Str);
                    $top = '';
                } elsif ( (%points{$<id>.Str}:exists) && (%points{$<from2>.Str}:exists) ) {
                    my $id = %points{$<id>.Str};
                    my $from2 = %points{$<from2>.Str};
                    %points{$<from1>.Str} = Point.new(x => 2 * $id.x - $from2.x, y => 2 * $id.y - $from2.y);
                    %x-y-to-points{"{2 * $id.x - $from2.x},{2 * $id.y - $from2.y}"} //= [];
                    %x-y-to-points{"{2 * $id.x - $from2.x},{2 * $id.y - $from2.y}"}.push($<from1>.Str);
                    $top = '';
                } else {
                    my $found-alias = False;
                    for %betweens.kv -> $key, $ids {
                        for $ids -> $pid {
                            if %points{$pid}:exists {
                                $found-alias = True;
                                %points{$<id>.Str} = Point.new( x => %points{$pid}.x, y => %points{$pid}.y);
                            }
                        }
                    }
                    @rules.push($rule) unless $found-alias;
                }
            }
        }
        say @rules.elems, " top: $top : $rule";
        
        last if %points{$needle}:exists;
    }

    #.say for %x-y-to-points.kv; 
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

