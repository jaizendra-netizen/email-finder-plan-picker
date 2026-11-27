package PlanPicker;
# Cheapest Findymail credit-based plan or Prospeo plan for a monthly email-finding job.
# Every rule comes from https://www.onegtmlab.dev/tool-directory/compare/findymail-vs-prospeo
# (page verified 25 Oct 2026, read 28 Nov 2026). Where the page is silent the value is undef
# and the CLI prints "not stated". Core Perl only.
use strict;
use warnings;
use POSIX qw(ceil);
use Exporter 'import';
our @EXPORT_OK = qw(findymail_need findymail_pick prospeo_need prospeo_pick prospeo_calls findymail_calls %FINDYMAIL %PROSPEO);
our $SOURCE = 'https://www.onegtmlab.dev/tool-directory/compare/findymail-vs-prospeo';
our $READ   = 'page verified 25 Oct 2026, read 28 Nov 2026';

# Findymail credit-based plans: finder and verifier credits a month, $ a month monthly, $ a month billed annually.
our %FINDYMAIL = (
    email_credit => 1,      # per verified email found; misses are free
    phone_credit => 10,     # per phone found, non-EU people only
    verify_credit => 1,     # per verification of an email you already have, whatever the result
    plans => [
        { name => 'Basic',         credits => 1000,   monthly => 49,  annual => 41 },
        { name => 'Starter',       credits => 5000,   monthly => 99,  annual => 83 },
        { name => 'Business',      credits => 15000,  monthly => 249, annual => 208 },
        { name => 'Business Plus', credits => 30000,  monthly => 399, annual => 333 },
        { name => 'Scale 50K',     credits => 50000,  monthly => 549, annual => 458 },
        { name => 'Scale 100K',    credits => 100000, monthly => 849, annual => 708 },
    ],
);

# Prospeo plans: credits a user a month, $ a user a month, enrich requests per day.
our %PROSPEO = (
    email_credit  => 1,     # per verified email found
    mobile_credit => 10,    # per mobile found, email included
    bulk_size     => 50,    # people per bulk enrich request
    plans => [
        { name => 'Starter', credits => 2000,  monthly => 49,  annual => 37,  per_sec => 5,  per_day => 2000 },
        { name => 'Growth',  credits => 5000,  monthly => 99,  annual => 74,  per_sec => 5,  per_day => 5000 },
        { name => 'Pro',     credits => 15000, monthly => 249, annual => 187, per_sec => 30, per_day => 500000 },
    ],
);

# Credits Findymail takes in a month. Returns { finder => n, verifier => n, emails_found, phones_found }.
# phones_found must be a subset of the people you ask a phone for; EU people get no phone.
sub findymail_need {
    my (%a) = @_;
    my $found  = int($a{people} * $a{hit_rate} + 0.5);
    my $phones = int(($a{phones} || 0) * (1 - ($a{eu_share} || 0)) * ($a{phone_hit_rate} // 1) + 0.5);
    return {
        emails_found => $found,
        phones_found => $phones,
        finder   => $found * $FINDYMAIL{email_credit} + $phones * $FINDYMAIL{phone_credit},
        verifier => ($a{verify_existing} || 0) * $FINDYMAIL{verify_credit},
    };
}

# Cheapest credit-based plan covering BOTH pools (finder and verifier credits are equal on every plan).
sub findymail_pick {
    my ($need, $billing) = @_;
    my $max = $need->{finder} > $need->{verifier} ? $need->{finder} : $need->{verifier};
    for my $p (@{ $FINDYMAIL{plans} }) {
        next if $p->{credits} < $max;
        return { %$p, price => $p->{$billing}, per_year => $p->{$billing} * 12 };
    }
    return undef;    # bigger than Scale 100K: Enterprise is a custom quote
}

# Prospeo credits: a person who also gets a mobile costs 10 (email included), the rest 1 per email.
sub prospeo_need {
    my (%a) = @_;
    my $found   = int($a{people} * $a{hit_rate} + 0.5);
    my $mobiles = int(($a{phones} || 0) * ($a{phone_hit_rate} // 1) + 0.5);
    $mobiles = $found if $mobiles > $found;
    return { emails_found => $found, mobiles_found => $mobiles,
             credits => ($found - $mobiles) * $PROSPEO{email_credit} + $mobiles * $PROSPEO{mobile_credit} };
}

# Cheapest plan: users needed = max(your users, credits / credits a user). Credits do not roll over.
sub prospeo_pick {
    my ($need, $billing, $min_users) = @_;
    $min_users ||= 1;
    my @rows;
    for my $p (@{ $PROSPEO{plans} }) {
        my $users = ceil($need->{credits} / $p->{credits});
        $users = $min_users if $users < $min_users;
        push @rows, { %$p, users => $users, price => $p->{$billing} * $users, per_year => $p->{$billing} * $users * 12 };
    }
    my ($best) = sort { $a->{per_year} <=> $b->{per_year} } @rows;
    return ($best, \@rows);
}

# Requests: Prospeo bulk enrich takes 50 per request; Findymail has no bulk endpoint (one call per person).
sub prospeo_calls {
    my ($people, $plan) = @_;
    my $calls = ceil($people / $PROSPEO{bulk_size});
    return { requests => $calls, seconds => $calls / $plan->{per_sec}, days => ceil($calls / $plan->{per_day}) };
}

sub findymail_calls { my ($people) = @_; return { requests => $people } }

1;
