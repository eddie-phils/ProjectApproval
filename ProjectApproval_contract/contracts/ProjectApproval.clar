
;; title: ProjectApproval
;; version: 1.0.0
;; summary: A transparent voting system for municipal construction and public works initiatives
;; description: This contract allows authorized users to propose, vote on, and track municipal projects with full transparency

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROJECT-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-VOTED (err u102))
(define-constant ERR-VOTING-CLOSED (err u103))
(define-constant ERR-INVALID-PROJECT-STATUS (err u104))
(define-constant ERR-UNAUTHORIZED-ROLE (err u105))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Project status constants
(define-constant STATUS-PROPOSED u0)
(define-constant STATUS-VOTING u1)
(define-constant STATUS-APPROVED u2)
(define-constant STATUS-REJECTED u3)
(define-constant STATUS-COMPLETED u4)

;; Voting roles
(define-constant ROLE-ADMIN u0)
(define-constant ROLE-COUNCIL-MEMBER u1)
(define-constant ROLE-CITIZEN u2)

;; Data variables
(define-data-var next-project-id uint u1)

;; Data maps for user roles
(define-map user-roles principal uint)

;; Data maps for projects
(define-map projects
    uint
    {
        title: (string-ascii 100),
        description: (string-ascii 500),
        budget: uint,
        proposer: principal,
        status: uint,
        votes-for: uint,
        votes-against: uint,
        voting-deadline: uint,
        created-at: uint
    }
)

;; Data maps for tracking votes
(define-map votes
    {project-id: uint, voter: principal}
    {vote: bool, voted-at: uint}
)

;; Initialize contract owner as admin
(map-set user-roles CONTRACT-OWNER ROLE-ADMIN)

;; Public function to assign roles (admin only)
(define-public (assign-role (user principal) (role uint))
    (begin
        (asserts! (is-eq (get-user-role tx-sender) ROLE-ADMIN) ERR-UNAUTHORIZED-ROLE)
        (asserts! (<= role ROLE-CITIZEN) ERR-UNAUTHORIZED-ROLE)
        (ok (map-set user-roles user role))
    )
)

;; Public function to propose a new project
(define-public (propose-project (title (string-ascii 100)) (description (string-ascii 500)) (budget uint) (voting-duration uint))
    (let
        (
            (project-id (var-get next-project-id))
            (current-block block-height)
            (deadline (+ current-block voting-duration))
        )
        (asserts! (>= (get-user-role tx-sender) ROLE-COUNCIL-MEMBER) ERR-UNAUTHORIZED-ROLE)
        (map-set projects project-id
            {
                title: title,
                description: description,
                budget: budget,
                proposer: tx-sender,
                status: STATUS-VOTING,
                votes-for: u0,
                votes-against: u0,
                voting-deadline: deadline,
                created-at: current-block
            }
        )
        (var-set next-project-id (+ project-id u1))
        (ok project-id)
    )
)

;; Public function to vote on a project
(define-public (vote-on-project (project-id uint) (vote-for bool))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
            (current-block block-height)
            (voter tx-sender)
        )
        (asserts! (>= (get-user-role voter) ROLE-CITIZEN) ERR-UNAUTHORIZED-ROLE)
        (asserts! (is-eq (get status project) STATUS-VOTING) ERR-VOTING-CLOSED)
        (asserts! (<= current-block (get voting-deadline project)) ERR-VOTING-CLOSED)
        (asserts! (is-none (map-get? votes {project-id: project-id, voter: voter})) ERR-ALREADY-VOTED)

        ;; Record the vote
        (map-set votes {project-id: project-id, voter: voter} {vote: vote-for, voted-at: current-block})

        ;; Update vote counts
        (if vote-for
            (map-set projects project-id (merge project {votes-for: (+ (get votes-for project) u1)}))
            (map-set projects project-id (merge project {votes-against: (+ (get votes-against project) u1)}))
        )
        (ok true)
    )
)

;; Public function to finalize voting and determine project status (admin only)
(define-public (finalize-project (project-id uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
            (current-block block-height)
        )
        (asserts! (is-eq (get-user-role tx-sender) ROLE-ADMIN) ERR-UNAUTHORIZED-ROLE)
        (asserts! (is-eq (get status project) STATUS-VOTING) ERR-INVALID-PROJECT-STATUS)
        (asserts! (>= current-block (get voting-deadline project)) ERR-VOTING-CLOSED)

        ;; Determine if project is approved (more votes for than against)
        (let
            (
                (new-status (if (> (get votes-for project) (get votes-against project))
                    STATUS-APPROVED
                    STATUS-REJECTED))
            )
            (map-set projects project-id (merge project {status: new-status}))
            (ok new-status)
        )
    )
)

;; Public function to mark project as completed (admin only)
(define-public (complete-project (project-id uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
        )
        (asserts! (is-eq (get-user-role tx-sender) ROLE-ADMIN) ERR-UNAUTHORIZED-ROLE)
        (asserts! (is-eq (get status project) STATUS-APPROVED) ERR-INVALID-PROJECT-STATUS)

        (map-set projects project-id (merge project {status: STATUS-COMPLETED}))
        (ok true)
    )
)

;; Read-only function to get user role
(define-read-only (get-user-role (user principal))
    (default-to u999 (map-get? user-roles user))
)

;; Read-only function to get project details
(define-read-only (get-project (project-id uint))
    (map-get? projects project-id)
)

;; Read-only function to get vote details
(define-read-only (get-vote (project-id uint) (voter principal))
    (map-get? votes {project-id: project-id, voter: voter})
)

;; Read-only function to check if user has voted on a project
(define-read-only (has-voted (project-id uint) (voter principal))
    (is-some (map-get? votes {project-id: project-id, voter: voter}))
)

;; Read-only function to get next project ID
(define-read-only (get-next-project-id)
    (var-get next-project-id)
)

;; Read-only function to get voting results
(define-read-only (get-voting-results (project-id uint))
    (match (map-get? projects project-id)
        project (some {
            votes-for: (get votes-for project),
            votes-against: (get votes-against project),
            status: (get status project),
            voting-deadline: (get voting-deadline project)
        })
        none
    )
)

;; Read-only function to check if voting is still active
(define-read-only (is-voting-active (project-id uint))
    (match (map-get? projects project-id)
        project (and
            (is-eq (get status project) STATUS-VOTING)
            (<= block-height (get voting-deadline project))
        )
        false
    )
)
