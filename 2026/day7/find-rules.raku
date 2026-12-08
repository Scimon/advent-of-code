sub MAIN(Str $target) {
    my @rules = 'input'.IO.lines.map({ $_.chomp });

    my @required = ($target);
    my @found;

    while @required {
        note @required.elems;
        my $current = @required.shift;
        my @new-rules = ();
        for @rules -> $rule {
            my $f = False;
            if $rule ~~ /^ $current " is at " / {
                @found.push($rule);
                $f = True;
            }
            if $rule ~~ /^ $current " is between " $<from1>=(\D+) " and " $<from2>=(\D+) $/ {
                @required.push($<from1>.Str) unless @found.grep({ $_ eq $<from1>.Str });
                @required.push($<from2>.Str) unless @found.grep({ $_ eq $<from2>.Str });
                @found.push($rule);
                $f = True;
            }
            if $rule ~~ /^ $<id>=(\D+) " is between $current and " $<from2>=(\D+) $/ {
                @required.push($<id>.Str) unless @found.grep({ $_ eq $<id>.Str });
                @required.push($<from2>.Str) unless @found.grep({ $_ eq $<from2>.Str });
                @found.push($rule);
                $f = True;
            }
            if $rule ~~ /^ $<id>=(\D+) " is between " $<from2>=(\D+) " and $current" $/ {
                @required.push($<id>.Str) unless @found.grep({ $_ eq $<id>.Str });
                @required.push($<from2>.Str) unless @found.grep({ $_ eq $<from2>.Str });
                @found.push($rule);
                $f = True;
            }
            if $rule ~~ /^ "$current is " .+  "from " $<from2>=(\D+) $/ {
                @required.push($<from2>.Str) unless @found.grep({ $_ eq $<from2>.Str });
                @found.push($rule);
                $f = True;
            }
            if $rule ~~ /^ $<from2>=(\D+) " is " .+  "from $current" $/ {
                @required.push($<from2>.Str) unless @found.grep({ $_ eq $<from2>.Str });
                @found.push($rule);
                $f = True;
            }

            @new-rules.push($rule) unless $f;
        }
        @rules = @new-rules;
    }
    say @found.join("\n");
}