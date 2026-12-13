// Test for robustness in the first layout iteration (#166).
// The warning about layout iterations in `tt run` is expected.

#import "@preview/layout-ltd:0.1.0": layout-limiter
#show: layout-limiter.with(max-iterations: 1)


#import "/lib.typ": *

#let darkblue = blue.darken(20%)

#show link: set text(fill: darkblue)

#let bib = ```
@article{abid2019gradio,
  title={Gradio: Hassle-free sharing and testing of ML models in the wild},
  author={Abid, Abubakar and Abdalla, Ali and Abid, Ali and Khan, Dawood},
  journal={arXiv preprint arXiv:1906.02569},
  year={2019},
  url={https://arxiv.org/abs/1906.02569},
}
```.text


#add-bib-resource(bib)

#refsection(style: numeric-style())[
  Article with URL: #cite("abid2019gradio")

  #print-bibliography()
]
