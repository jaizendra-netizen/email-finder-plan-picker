use strict;
use warnings;
use Test::More;
use FindBin qw($Bin);
use lib "$Bin/../lib";
use PlanPicker qw(findymail_need findymail_pick prospeo_need prospeo_pick prospeo_calls findymail_calls);

# Findymail
my $n = findymail_need(people => 1000, hit_rate => 0.5, phones => 0);
is $n->{finder}, 500, '1 finder credit per email found';
is $n->{verifier}, 0, 'no verifier credits unless you verify';

$n = findymail_need(people => 1000, hit_rate => 1, phones => 100, eu_share => 0.5);
is $n->{phones_found}, 50, 'EU people get no phone';
is $n->{finder}, 1000 + 50 * 10, '10 finder credits per phone';

$n = findymail_need(people => 100, hit_rate => 1, verify_existing => 300);
is $n->{verifier}, 300, '1 verifier credit per verification';

my $p = findymail_pick({ finder => 900, verifier => 0 }, 'monthly');
is $p->{name}, 'Basic', 'Basic covers 1,000';
is $p->{price}, 49, 'Basic monthly price';
$p = findymail_pick({ finder => 900, verifier => 0 }, 'annual');
is $p->{price}, 41, 'Basic annual price';
is $p->{per_year}, 41 * 12, 'per year';

$p = findymail_pick({ finder => 500, verifier => 5200 }, 'monthly');
is $p->{name}, 'Business', 'the larger pool decides the plan';

$p = findymail_pick({ finder => 100001, verifier => 0 }, 'monthly');
is $p, undef, 'above Scale 100K is a quote';

is findymail_calls(250)->{requests}, 250, 'no bulk endpoint, one call per person';

# Prospeo
my $q = prospeo_need(people => 1000, hit_rate => 0.5, phones => 0);
is $q->{credits}, 500, '1 credit per email found';
$q = prospeo_need(people => 1000, hit_rate => 1, phones => 100);
is $q->{credits}, 900 + 100 * 10, 'a mobile costs 10 with the email included';
$q = prospeo_need(people => 10, hit_rate => 0.5, phones => 50);
is $q->{mobiles_found}, 5, 'mobiles cannot exceed people found';

my ($best, $rows) = prospeo_pick({ credits => 1500 }, 'monthly', 1);
is $best->{name}, 'Starter', 'Starter covers 1,500';
is $best->{price}, 49, 'Starter monthly';
($best, $rows) = prospeo_pick({ credits => 4500 }, 'monthly', 1);
my %by = map { $_->{name} => $_ } @$rows;
is $by{Starter}->{users}, 3, '3 Starter users for 4,500 credits';
is $by{Starter}->{price}, 147, 'Starter x 3';
is $best->{name}, 'Growth', 'Growth is cheaper than 3 Starter users ($99 vs $147)';
($best, $rows) = prospeo_pick({ credits => 100 }, 'annual', 3);
is $best->{users}, 3, 'minimum users respected';
is $best->{price}, 37 * 3, 'annual per user price';

my $c = prospeo_calls(1000, $PlanPicker::PROSPEO{plans}[0]);
is $c->{requests}, 20, 'bulk of 50 per request';
is $c->{seconds}, 4, '5 a second on Starter';
is $c->{days}, 1, 'under 2,000 a day';
$c = prospeo_calls(200000, $PlanPicker::PROSPEO{plans}[0]);
is $c->{requests}, 4000;
is $c->{days}, 2, '2,000 a day cap on Starter';

done_testing;
