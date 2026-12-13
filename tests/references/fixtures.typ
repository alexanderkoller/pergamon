#let entries = ```
@manual{manual, author={Jane Doe}, editor={Tim Roe}, title={Manual}, subtitle={Details},
  titleaddon={Addendum}, language={english}, location={Berlin}, publisher={Press},
  date={2020}, origdate={1900}, doi={10.1234/abc}, url={https://example.org},
  urldate={2021-02-03}, eprint={1234.56789}, eprinttype={arXiv}}
@article{article, author={Jane Doe}, title={Paper}, journaltitle={Journal},
  journalsubtitle={Science}, issuetitle={Special}, issuesubtitle={Topic},
  volume={12}, number={3}, eid={123}, pages={11-22}, date={2022}}
@inproceedings{talk, author={Jane Doe}, title={Paper}, maintitle={Collected},
  mainsubtitle={Works}, booktitle={Proceedings}, booksubtitle={Volume},
  eventtitle={Conference}, eventdate={2020-03-01}}
@inbook{chapter, author={Jane Doe}, bookauthor={John Smith}, title={Chapter}, booktitle={Book}}
@online{web, title={Website}, translator={Tim Roe}, url={https://example.org}}
```.text

#let fields = (
  manual: ("author", "editor", "title", "subtitle", "titleaddon", "language",
    "location", "publisher", "date", "doi", "url", "urldate", "eprint"),
  article: ("journaltitle", "journalsubtitle", "issuetitle", "issuesubtitle", "number", "volume", "eid", "pages"),
  talk: ("maintitle", "mainsubtitle", "booktitle", "booksubtitle", "eventdate"),
  chapter: ("bookauthor",),
  web: ("translator",),
)
#let show-ids = (print-url: true, print-doi: true, print-eprint: true)
