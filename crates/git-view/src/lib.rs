//! The Git views: the Changes tab, with what a thread's runs changed, and the
//! thread's pull request.

pub mod changes_panel;
pub mod pull_request_panel;

gpui_kit::actions!(
    tern,
    [
        /// Copies the number of the thread's pull request.
        CopyPullRequestNumber,
    ]
);
