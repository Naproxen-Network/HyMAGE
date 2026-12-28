# HyMAGE MATLAB V2

## Overview

This repository provides a collection of MATLAB scripts for analyzing structural properties, higher-order interactions, and temporal patterns in hypergraphs.

The toolkit supports consistent statistical analysis and publication-quality visualization across different hypergraph datasets.

## Supported Analysis

- Node degree distribution
- Hyperedge size distribution
- Hyperedge intersection size distribution
- Singular value distribution
- Intersecting hyperedge pairs
- Group degree distribution
- Hypercoreness distribution
- Power-law persistence
- Temporal locality
- Community structures

Example input

```text
1 2 3
2 3 4 5
```

Supported input formats

| Format | Description |
|--------|-------------|
| `nodes` | Each line contains node identifiers only |
| `edge_id` | The first column contains the hyperedge identifier |

## Quick Start

Download the repository and add the directory to your MATLAB working path.

### Run the analysis

```matlab
example_usage('dataset.txt', 'nodes');
```

### Run with explicit hyperedge identifiers

```matlab
example_usage('dataset.txt', 'edge_id');
```

### Run individual analysis functions

```matlab
hypergraph = load_hypergraph_data('dataset.txt', 'Dataset', 'nodes');

analyze_degrees(hypergraph);
analyze_hyperedge_sizes(hypergraph);
analyze_intersection_sizes(hypergraph);
analyze_singular_values(hypergraph);
analyze_intersecting_pairs(hypergraph);
analyze_group_degrees(hypergraph);
analyze_hypercoreness(hypergraph);
analyze_power_law_persistence(hypergraph);
analyze_temporal_locality(hypergraph);
analyze_community_structures(hypergraph);
```

## Version

**V2 — Robust Version**

Designed for reliable hypergraph analysis, consistent statistical evaluation, and scientific visualization.