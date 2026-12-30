# weathership identity

## What weathership is

weathership builds open-source infrastructure for federated engines,
agents, and data products. [Signals](https://github.com/weathership/signals)
is the foundation: the protocol, scheduler, and warehouse independent
projects attach to. Gaius, Ægir, Atelier, Reach, Vigil, and Hermes
keep their own engines; they meet on that lattice.

The name is a compound. A *weather ship* was once a vessel stationed in
open ocean for the express purpose of gathering atmospheric data: a
floating instrument that turned uncertainty into signal so that the ships
following behind could plan their crossing. Signals plays that role for
the rest of the fleet. We are not the destination. We are the station
that keeps watch on the way there.

## Tagline

> He who saw the Deep, the country's foundation,
> who knew the proper ways, was wise in everything!
> Gilgamesh, who saw the Deep, the country's foundation,
> who knew the proper ways, was wise in everything!

*Epic of Gilgamesh*, Tablet I, translated by Andrew George.

## Mission

To build durable, transparent infrastructure — systems whose behavior
is inspectable, whose decisions can be traced, and whose failure modes
are documented before they're hit. We release as open source by default
because the systems we want to exist need to be reviewable by the people
who depend on them.

## Values

We hold three.

**Open.** The software ships under permissive licenses. The architectural
decisions are written down. The trade-offs we made — and the ones we
didn't — are visible to anyone who wants to read them.

**Transparent.** When we say a system does something, it does that thing.
When it doesn't, the gap is named. We don't paper over uncertainty with
confidence we haven't earned.

**Durable.** We optimize for the system that's still useful in five years
over the demo that's compelling next week. Boring choices, written down,
for the long crossing.

## What weathership isn't

We don't promise emergence, sentience, or revolutions.

## Origin

weathership was started by Ryan Hill in 2026 as the umbrella for
several related strands of work. Signals is the hub those strands
attach to: a federated control plane, warehouse, and scheduler.
Around it sit hierarchical sequence models (Ægir), a Dempster–Shafer
classification workbench (Atelier), a cognition engine and grid
interface (Gaius), and an event-sourced actor system for distributed
manufacturing (Reach). The common thread is reading conditions and
acting on them — occupancy on a GPU lattice, belief intervals on a
column, events on a factory floor.

The projects predate the umbrella. The umbrella exists because the
projects benefit from being held together.
