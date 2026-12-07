class Lights {
    has %.lights;

    method parse-file($filename) {
        for $filename.IO.lines -> $line {
            $line.chomp;
            $line ~~ m/^ $<first>=(\d+) "-" $<second>=(\d+) $<rest>=("," ((\d+)+ %% ","))? $/;
            self.add-connection($<first>.Int, $<second>.Int);
            if $<rest> {
                for $<rest>[0].Str.split(",") -> $extra {
                    self.add-connection($<first>.Int, $extra.Int);
                }
            }
        }
    }

    method find-corners() {
        return %.lights.keys.grep({ %.lights{$_}.elems == 2 });
    }

    method find-edges() {
        return %.lights.keys.grep({ %.lights{$_}.elems == 3 });
    }

    method add-connection($first, $second) {
        %.lights{$first} //= [];
        %.lights{$first}.push($second);
        %.lights{$second} //= [];
        %.lights{$second}.push($first);
    }

    method remove-light($light) {
        if %.lights{$light}:exists {
            for @(%.lights{$light}) -> $connected {
                %.lights{$connected} = [@(%.lights{$connected}).grep({ $_ != $light })];
            }
            %.lights{$light}:delete;
        }
    }   

    method light-count() {
        return %.lights.keys.elems;
    }

    method gist() { %.lights.keys.sort.join(", ") }
}

sub MAIN(1, $filename) {
    my $lights = Lights.new;
    $lights.parse-file($filename);
    while $lights.light-count > 1 {
        say $lights;
        my @corners = $lights.find-corners;
        my @edges = $lights.find-edges;
        for @corners -> $corner {
            $lights.remove-light($corner);
        }
        for @edges -> $edge {
            $lights.remove-light($edge);
        }
    }
    say $lights;
}