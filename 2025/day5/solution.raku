sub parse($input) {
    my $ranges = [];
    my $ingredients = [];

    for $input.IO.lines -> $line {
        $line.chomp;
        say $line;
        if $line ~~ m/^ (\d+) "-" (\d+) $/ {
            say "Matched range: $0-$1";
            my $range = $0.Int .. $1.Int;
            push $ranges, $range;
            next;
        }
        if $line ~~ m/^(\d+)$/ {
            say "Matched ingredient: $0";
            push $ingredients, $0.Int;
            next;
        }
    }
    return ($ranges, $ingredients);
}

sub in-range($value, $range) {
    say "Checking range: ", $range.min, "-", $range.max;
    return $value >= $range.min && $value <= $range.max;
}



multi sub MAIN(1, $input) {
    my ( $ranges, $ingredients ) = parse($input);
    say "Ranges: ", $ranges;
    say "Ingredients: ", $ingredients;
    my $count = 0;
    for @$ingredients -> $ingredient {
        say "Checking ingredient: $ingredient";
        for @$ranges -> $range {
            say "Checking against range: ", $range.min, "-", $range.max;
            if in-range($ingredient, $range) {
                $count++;
                last;
            }
        }
    }
    say "Total matches: $count";
}