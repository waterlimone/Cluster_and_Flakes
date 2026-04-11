# Overview

Nextflow orchestrated Nix -> Container Polars Pipeline for Survivability analysis or general data processing. Uses nix to define a minimal distroless container for the Python Polars
steps and Nextflow for orchestration and checkpointing.

# TODO
- Add the rest of the steps and graphing output
- Make a branch for AWS integration
- Remove Bash and use a more minimal shell in the container to reduce attack vectors.
- Add unit tests for Polars