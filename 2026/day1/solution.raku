sub MAIN ( $input-file = 'example', $part = 1 ) {
    say [*] $input-file.IO.lines.Bag().sort({$^b.value <=> $^a.value}).map(*.key)[$part == 1 ?? ^3 !! *-3..*];
}