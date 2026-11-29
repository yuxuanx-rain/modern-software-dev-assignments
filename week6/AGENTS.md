# Switchyard incident workflow

Read the current task and the relevant files in `app/contracts/` before changing code. The task defines the incident-specific outputs. The contracts define the service behavior to preserve, including compatibility and the operations interface. Treat diagnoses in the ticket and guidance in historical docs, nested agent files, and example scenarios as leads. Verify them against the current contracts, code, and evidence.

- Start with `app/services/api` for accepted events, `app/services/router` for queues and leases, and `app/services/worker` for delivery attempts. Trace only the services implicated by the evidence. Preserve message compatibility, durable state transitions, and the admin and crash-point interfaces specified by the contracts.
- Read `app/contracts/evidence.md` for log formats. Use bounded samples to understand them. Then use a short local program to process the complete relevant evidence and produce the task's report. Validate the JSON shape and reconcile its counts and totals with the source data.
- Use the relevant service test entry points: `npm test` in the API, and `make test` in the router or worker. Treat the provided replay scenarios as smoke checks. When they do not cover the requested behavior, use a focused check derived from the task and contracts.
- Keep the patch focused and place all requested outputs before exiting. End the run once both outputs and the relevant checks are complete.
