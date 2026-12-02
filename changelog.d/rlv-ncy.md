### Added

- `RiddlerLiveView.Journey` names the sets of element types it draws, `riddler.screens/1` and `riddler.screens/2`, then each set in its new `sets` assign, on every present and re-present: it calls a host's optional `present/2` with `%{"supports" => names}` where the host exports it, and otherwise calls `present/1` and fits the answer with `Riddler.Journey.fit/2`.
- After a submit or a back, `RiddlerLiveView.Journey` asks a host's `present/2` again for the answer it draws where the host exports one, and otherwise fits the answer `submit/2` or `back/2` gave with `Riddler.Journey.fit/2`.
- A re-present's draft carries `"supports"`, the same names, for the host's `re_present` function to pass on to riddler.
- `RiddlerLiveView.Journey` draws the `unsupported_elements` waiting answer riddler gives for a screen it cannot fit as the waiting answer it is, with `data-riddler-reason="unsupported_elements"` and no retry, from a re-present as from a present.
- `frame/1` takes the component map as `components`.

### Changed

- A host that draws an element of its own kind passes its type set: put the set in the Journey's `sets` assign and export `present/2`, passing the names it is handed on to `Riddler.Journey.present/3` with the set under `"sets"`. A host that exports only `present/1` now has a screen showing its kind drawn as the `unsupported_elements` waiting answer, since `Riddler.Journey.fit/2` knows riddler's own sets alone.

### Fixed

- A host's component in the component map is handed `id_prefix`, so the ids it derives can follow the Journey's and two Journeys on one page share none.
- A finding that names an element of a host's kind is drawn once, by the host's component, and no longer also by the frame above the elements.
