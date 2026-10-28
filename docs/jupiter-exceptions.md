# Jupiter exceptions

Follows Jupiter style standard 1.1. No UI-stack or style exceptions selected. The desktop uses WinUI 3/C#, shared Jupiter.UI, a generated protobuf C ABI and the existing Rust domain library. The single-campaign document workspace uses a narrative record with a right party/action inspector; there are no document tabs because only one campaign can be open. The CLI remains a separate development front end. No tactical canvas or content palette is introduced by this increment.

Platform minimum, 28 October 2026: retain Jupiter.UI's Windows 11 build 26100 minimum. This departs from stack-reference section 2's oldest-serviced-release default for Enterprise/Education: 23H2 remains serviced until 10 November 2026 but is excluded because the shared library already requires 24H2. Home/Pro support begins at 25H2 because 24H2 is out of servicing. No UI-stack or style exception is taken.
