multi sub MAIN(1,Str $input-file) {
    my ($seed, $password-start, $password-length) = parse-input($input-file);
    my $password = $seed;
    my $index = 0;
    while $password.codes < ($password-start + $password-length) {
        my $part = $password.substr($index,$index+1).flip;
        $password ~= $part;
        $index++;
    }
    $password.substr($password-start-1, $password-length).say;
}

multi sub MAIN(2,Str $input-file) {
    my ($seed, $password-start, $password-length) = parse-input($input-file);
    $password-start += 100000000000000;
    my $password = $seed;
    my $index = 0;
    while $password.codes < ($password-start + $password-length) {
        my $part = $password.substr($index,$index+1).flip;
        $password ~= $part;
        $index++;
    }
    $password.substr($password-start-1, $password-length).say;
}


sub parse-input(Str $input-file) {
    my @lines = $input-file.IO.lines;
    @lines[0] ~~ m/^ "Seed: " (.+) $/;
    my $seed = $0.Str;
    @lines[1] ~~ m/^ "Password start: " (\d+) $/;
    my $password-start = $0.Int;
    @lines[2] ~~ m/^ "Password length: " (\d+) $/;
    my $password-length = $0.Int;
    return ($seed, $password-start, $password-length);
}

multi sub MAIN('TEST') {
    my %indices;
    my $index = 0;
    for 'abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc'.comb -> $c {
        %indices{$c} //= [];
        %indices{$c}.push($index);
        $index++;
    }
    for %indices.keys.sort -> $char {
        my $positions = %indices{$char};
        say "$char: {@($positions).join(',')} {@($positions).rotor(2=>-1).map({ $_[1]-$_[0] }).join(',')}";
    }
}