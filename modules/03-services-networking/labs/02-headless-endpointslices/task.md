# Lab 03-02 · Headless Services and EndpointSlices (12 min)

**Goal:** see how endpoints are produced, read their readiness, and wire a Service by hand.
**Docs:** https://kubernetes.io/docs/concepts/services-networking/service/#headless-services · https://kubernetes.io/docs/concepts/services-networking/endpoint-slices/ · https://kubernetes.io/docs/concepts/services-networking/service/#services-without-selectors

## Task (namespace `n02`)
1. StatefulSet `db` expects a **headless** Service named `db` (port 80, selector `app=db`). Create it. Then `nslookup db-0.db.n02.svc.cluster.local` must work from pod `client`.
2. Service `web` selects 3 pods, but not all of them are Ready. Write the number of **ready** endpoints in its EndpointSlice(s) to `~/cka-answers/n02-ready.txt`. Don't fix anything here.
3. Create Service `legacy` (port 80, **no selector**) and an EndpointSlice `legacy-1` that sends it to the IP of pod `legacy-backend` on port 80. `wget http://legacy` from `client` must work.
