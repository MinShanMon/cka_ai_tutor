## Hint 1
- Traffic split: **one rule** with two `backendRefs`, each with a `weight`.
- Header match: a rule with `matches: [{headers: [{name: X-Canary, value: "true"}]}]`, plus a second rule with no match for the default.

## Hint 2
When several rules match, the most specific one wins: a header match beats no match, and longer paths beat shorter ones. Order in the YAML doesn't matter for precedence.

## Hint 3
```yaml
rules:
- matches: [{headers: [{name: X-Canary, value: "true"}]}]
  backendRefs: [{name: app-v2, port: 80}]
- backendRefs: [{name: app-v1, port: 80}]
```
For `legacy`, convert each Ingress path to `matches: [{path: {type: PathPrefix, value: /api}}]`.
