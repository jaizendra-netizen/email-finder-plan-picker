# email-finder-plan-picker

A small Perl command-line tool (core modules only) for the comparison
[Findymail vs Prospeo](https://www.onegtmlab.dev/tool-directory/compare/findymail-vs-prospeo) in the OneGTMLab tool directory.
Give it the people you look up in a month, your hit rate and how many mobiles you want, and it picks the cheapest Findymail credit-based plan and the cheapest Prospeo plan.
The page was verified on 25 Oct 2026 and read again on 28 Nov 2026; where it is silent the tool prints "not stated".

What the page says, and what the tool does with it:

- **Findymail credits:** 1 finder credit per verified email found, misses are free, 10 credits per phone found for non-EU people only, and a verification of an email you already have costs 1 verifier credit whatever the result.
  The credit-based plans have equal finder and verifier pools: Basic 1,000 ($49 monthly, $41 a month billed annually), Starter 5,000 ($99 or $83), Business 15,000 ($249 or $208), Business Plus 30,000 ($399 or $333),
  Scale 50K ($549 or $458) and Scale 100K ($849 or $708). Credits roll over up to 2x the plan allowance. The usage-based plans publish no numeric limits, so they are not modelled; Enterprise is a quote.
  The tool takes the larger of your two pools and picks the cheapest plan that covers it; `--eu-share` removes phones for EU people.
- **Prospeo credits:** 1 credit per verified email found, 10 per mobile found with the email included, nothing when there is no match. Plans are per user: Starter 2,000 credits ($49 monthly, $37 a month billed yearly),
  Growth 5,000 ($99 or $74), Pro 15,000 ($249 or $187); credits reset at renewal and do not roll over. The tool works out how many users each plan needs and which is cheapest (the page says credits are per user; whether they pool is not stated, so it adds them up).
- **Speed and calls:** Prospeo bulk enrich takes 50 people per request, with enrich limits of 5 a second and 2,000 a day on Starter, 5 a second and 5,000 a day on Growth, 30 a second and 500,000 a day on Pro.
  Findymail has no bulk endpoint, one call per person, with limits on simultaneous requests (300 at once for name search and verify), so the tool prints its time as not stated.

```bash
perl bin/email-finder-plan-picker --people 4000 --hit-rate 0.7 --phones 300 --eu-share 0.3 --verify 500
perl bin/email-finder-plan-picker --people 20000 --hit-rate 0.6 --billing annual --users 2
```

Hit rate, phones and verifications are your numbers; the page gives none. Prices change, so re-read the page before you rely on a figure.

## Test

```bash
prove -l t
```

The list sizes and rates in `examples/` are made up for illustration. MIT licensed.
