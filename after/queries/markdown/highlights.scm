; extends

; 1. Conceal ATX heading hashes (#, ##, etc.)
((atx_h1_marker) @conceal (#set! conceal ""))
((atx_h2_marker) @conceal (#set! conceal ""))
((atx_h3_marker) @conceal (#set! conceal ""))
((atx_h4_marker) @conceal (#set! conceal ""))
((atx_h5_marker) @conceal (#set! conceal ""))
((atx_h6_marker) @conceal (#set! conceal ""))

; 2. Replace unordered list markers (-, *, +) with a clean bullet dot
([
  (list_marker_minus)
  (list_marker_star)
  (list_marker_plus)
] @conceal (#set! conceal "•"))

; 3. Replace task list checkboxes with Unicode checkmarks
((task_list_marker_unchecked) @conceal (#set! conceal "☐"))
((task_list_marker_checked) @conceal (#set! conceal "☑"))

