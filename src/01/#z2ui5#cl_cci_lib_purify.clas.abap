* =====================================================================
* GENERATED FILE - DO NOT EDIT
* lib/purify.js - dompurify@3.5.1 dist/purify.min.js
* Licence: (MPL-2.0 OR Apache-2.0) - the text is in LICENSES-THIRD-PARTY.txt of
* abap2UI5-addons/custom-controls.
* A terser print of the published file, without comments and layout.
* Served as z2ui5-name=lib/purify.js, hash 66ed56e6425d6352.
*
* The copyright notices and licence texts of what this file carries:
*
* ============================================================================
* dompurify 3.5.1  -  (MPL-2.0 OR Apache-2.0)
* https://github.com/cure53/DOMPurify
* ============================================================================
*
*
*                                  Apache License
*                            Version 2.0, January 2004
*                         http://www.apache.org/licenses/
*
*    TERMS AND CONDITIONS FOR USE, REPRODUCTION, AND DISTRIBUTION
*
*    1. Definitions.
*
*       "License" shall mean the terms and conditions for use, reproduction,
*       and distribution as defined by Sections 1 through 9 of this document.
*
*       "Licensor" shall mean the copyright owner or entity authorized by
*       the copyright owner that is granting the License.
*
*       "Legal Entity" shall mean the union of the acting entity and all
*       other entities that control, are controlled by, or are under common
*       control with that entity. For the purposes of this definition,
*       "control" means (i) the power, direct or indirect, to cause the
*       direction or management of such entity, whether by contract or
*       otherwise, or (ii) ownership of fifty percent (50%) or more of the
*       outstanding shares, or (iii) beneficial ownership of such entity.
*
*       "You" (or "Your") shall mean an individual or Legal Entity
*       exercising permissions granted by this License.
*
*       "Source" form shall mean the preferred form for making modifications,
*       including but not limited to software source code, documentation
*       source, and configuration files.
*
*       "Object" form shall mean any form resulting from mechanical
*       transformation or translation of a Source form, including but
*       not limited to compiled object code, generated documentation,
*       and conversions to other media types.
*
*       "Work" shall mean the work of authorship, whether in Source or
*       Object form, made available under the License, as indicated by a
*       copyright notice that is included in or attached to the work
*       (an example is provided in the Appendix below).
*
*       "Derivative Works" shall mean any work, whether in Source or Object
*       form, that is based on (or derived from) the Work and for which the
*       editorial revisions, annotations, elaborations, or other modifications
*       represent, as a whole, an original work of authorship. For the purposes
*       of this License, Derivative Works shall not include works that remain
*       separable from, or merely link (or bind by name) to the interfaces of,
*       the Work and Derivative Works thereof.
*
*       "Contribution" shall mean any work of authorship, including
*       the original version of the Work and any modifications or additions
*       to that Work or Derivative Works thereof, that is intentionally
*       submitted to Licensor for inclusion in the Work by the copyright owner
*       or by an individual or Legal Entity authorized to submit on behalf of
*       the copyright owner. For the purposes of this definition, "submitted"
*       means any form of electronic, verbal, or written communication sent
*       to the Licensor or its representatives, including but not limited to
*       communication on electronic mailing lists, source code control systems,
*       and issue tracking systems that are managed by, or on behalf of, the
*       Licensor for the purpose of discussing and improving the Work, but
*       excluding communication that is conspicuously marked or otherwise
*       designated in writing by the copyright owner as "Not a Contribution."
*
*       "Contributor" shall mean Licensor and any individual or Legal Entity
*       on behalf of whom a Contribution has been received by Licensor and
*       subsequently incorporated within the Work.
*
*    2. Grant of Copyright License. Subject to the terms and conditions of
*       this License, each Contributor hereby grants to You a perpetual,
*       worldwide, non-exclusive, no-charge, royalty-free, irrevocable
*       copyright license to reproduce, prepare Derivative Works of,
*       publicly display, publicly perform, sublicense, and distribute the
*       Work and such Derivative Works in Source or Object form.
*
*    3. Grant of Patent License. Subject to the terms and conditions of
*       this License, each Contributor hereby grants to You a perpetual,
*       worldwide, non-exclusive, no-charge, royalty-free, irrevocable
*       (except as stated in this section) patent license to make, have made,
*       use, offer to sell, sell, import, and otherwise transfer the Work,
*       where such license applies only to those patent claims licensable
*       by such Contributor that are necessarily infringed by their
*       Contribution(s) alone or by combination of their Contribution(s)
*       with the Work to which such Contribution(s) was submitted. If You
*       institute patent litigation against any entity (including a
*       cross-claim or counterclaim in a lawsuit) alleging that the Work
*       or a Contribution incorporated within the Work constitutes direct
*       or contributory patent infringement, then any patent licenses
*       granted to You under this License for that Work shall terminate
*       as of the date such litigation is filed.
*
*    4. Redistribution. You may reproduce and distribute copies of the
*       Work or Derivative Works thereof in any medium, with or without
*       modifications, and in Source or Object form, provided that You
*       meet the following conditions:
*
*       (a) You must give any other recipients of the Work or
*           Derivative Works a copy of this License; and
*
*       (b) You must cause any modified files to carry prominent notices
*           stating that You changed the files; and
*
*       (c) You must retain, in the Source form of any Derivative Works
*           that You distribute, all copyright, patent, trademark, and
*           attribution notices from the Source form of the Work,
*           excluding those notices that do not pertain to any part of
*           the Derivative Works; and
*
*       (d) If the Work includes a "NOTICE" text file as part of its
*           distribution, then any Derivative Works that You distribute must
*           include a readable copy of the attribution notices contained
*           within such NOTICE file, excluding those notices that do not
*           pertain to any part of the Derivative Works, in at least one
*           of the following places: within a NOTICE text file distributed
*           as part of the Derivative Works; within the Source form or
*           documentation, if provided along with the Derivative Works; or,
*           within a display generated by the Derivative Works, if and
*           wherever such third-party notices normally appear. The contents
*           of the NOTICE file are for informational purposes only and
*           do not modify the License. You may add Your own attribution
*           notices within Derivative Works that You distribute, alongside
*           or as an addendum to the NOTICE text from the Work, provided
*           that such additional attribution notices cannot be construed
*           as modifying the License.
*
*       You may add Your own copyright statement to Your modifications and
*       may provide additional or different license terms and conditions
*       for use, reproduction, or distribution of Your modifications, or
*       for any such Derivative Works as a whole, provided Your use,
*       reproduction, and distribution of the Work otherwise complies with
*       the conditions stated in this License.
*
*    5. Submission of Contributions. Unless You explicitly state otherwise,
*       any Contribution intentionally submitted for inclusion in the Work
*       by You to the Licensor shall be under the terms and conditions of
*       this License, without any additional terms or conditions.
*       Notwithstanding the above, nothing herein shall supersede or modify
*       the terms of any separate license agreement you may have executed
*       with Licensor regarding such Contributions.
*
*    6. Trademarks. This License does not grant permission to use the trade
*       names, trademarks, service marks, or product names of the Licensor,
*       except as required for reasonable and customary use in describing the
*       origin of the Work and reproducing the content of the NOTICE file.
*
*    7. Disclaimer of Warranty. Unless required by applicable law or
*       agreed to in writing, Licensor provides the Work (and each
*       Contributor provides its Contributions) on an "AS IS" BASIS,
*       WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or
*       implied, including, without limitation, any warranties or conditions
*       of TITLE, NON-INFRINGEMENT, MERCHANTABILITY, or FITNESS FOR A
*       PARTICULAR PURPOSE. You are solely responsible for determining the
*       appropriateness of using or redistributing the Work and assume any
*       risks associated with Your exercise of permissions under this License.
*
*    8. Limitation of Liability. In no event and under no legal theory,
*       whether in tort (including negligence), contract, or otherwise,
*       unless required by applicable law (such as deliberate and grossly
*       negligent acts) or agreed to in writing, shall any Contributor be
*       liable to You for damages, including any direct, indirect, special,
*       incidental, or consequential damages of any character arising as a
*       result of this License or out of the use or inability to use the
*       Work (including but not limited to damages for loss of goodwill,
*       work stoppage, computer failure or malfunction, or any and all
*       other commercial damages or losses), even if such Contributor
*       has been advised of the possibility of such damages.
*
*    9. Accepting Warranty or Additional Liability. While redistributing
*       the Work or Derivative Works thereof, You may choose to offer,
*       and charge a fee for, acceptance of support, warranty, indemnity,
*       or other liability obligations and/or rights consistent with this
*       License. However, in accepting such obligations, You may act only
*       on Your own behalf and on Your sole responsibility, not on behalf
*       of any other Contributor, and only if You agree to indemnify,
*       defend, and hold each Contributor harmless for any liability
*       incurred by, or claims asserted against, such Contributor by reason
*       of your accepting any such warranty or additional liability.
*
*    END OF TERMS AND CONDITIONS
*
*    APPENDIX: How to apply the Apache License to your work.
*
*       To apply the Apache License to your work, attach the following
*       boilerplate notice, with the fields enclosed by brackets "[]"
*       replaced with your own identifying information. (Don't include
*       the brackets!)  The text should be enclosed in the appropriate
*       comment syntax for the file format. We also recommend that a
*       file or class name and description of purpose be included on the
*       same "printed page" as the copyright notice for easier
*       identification within third-party archives.
*
*    Copyright [yyyy] [name of copyright owner]
*
*    Licensed under the Apache License, Version 2.0 (the "License");
*    you may not use this file except in compliance with the License.
*    You may obtain a copy of the License at
*
*        http://www.apache.org/licenses/LICENSE-2.0
*
*    Unless required by applicable law or agreed to in writing, software
*    distributed under the License is distributed on an "AS IS" BASIS,
*    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
*    See the License for the specific language governing permissions and
*    limitations under the License.
*
* Generated by tools/app2abap.mjs. Change the sources and run
* 'npm run build' to regenerate; CI fails any manual edit here.
* =====================================================================
CLASS /z2ui5/cl_cci_lib_purify DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! @parameter result | the text of this class - see the header
    CLASS-METHODS get
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

    CLASS-METHODS part_01
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS /z2ui5/cl_cci_lib_purify IMPLEMENTATION.

  METHOD get.

    result = part_01( ).

  ENDMETHOD.

  METHOD part_01.

    result = `/*! dompurify 3.5.1 - (MPL-2.0 OR Apache-2.0)` && |\n| &&
             ` * The licence texts: the header of the ABAP class that serves this file, and` && |\n| &&
             ` * LICENSES-THIRD-PARTY.txt of https://github.com/abap2UI5-addons/custom-controls */` && |\n| &&
             `(function(e,t){typeof exports==``object``&&typeof module<``u``?module.exports=t():typeof define==``function``&&define.amd?define([],t):(e=typeof globalThis<``u``?globalThis:e||self,e.DOMPurify=t())})(` &&
             `this,function(){"use strict";function e(e,t){this.v=e,this.k=t}function t(e,t){(t==null||t>e.length)&&(t=e.length);for(var n=0,r=Array(t);n<t;n++)r[n]=e[n];return r}function n(e,t){var n=e==null?null:` &&
             `typeof Symbol<``u``&&e[Symbol.iterator]||e[``@@iterator``];if(Array.isArray(e)&&(n==null||n===(typeof Symbol<``u``&&[][Symbol.iterator])||n===[][``@@iterator``]))return e;if(n!=null){var r,i,a,o,s=[],` &&
             `c=!0,l=!1;try{if(a=(n=n.call(e)).next,t===0){if(Object(n)!==n)return;c=!1}else for(;!(c=(r=a.call(n)).done)&&(s.push(r.value),s.length!==t);c=!0);}catch(e){l=!0,i=e}finally{try{if(!c&&n.return!=null&&` &&
             `(o=n.return(),Object(o)!==o))return}finally{if(l)throw i}}return s}}function r(){throw TypeError(``Invalid attempt to destructure non-iterable instance.\nIn order to be iterable, non-array objects mus` &&
             `t have a [Symbol.iterator]() method.``)}function i(e,t){return n(e,t)||a(e,t)||r()}function a(e,n){if(e){if(typeof e==``string``)return t(e,n);var r={}.toString.call(e).slice(8,-1);return r===``Object` &&
             ```&&e.constructor&&(r=e.constructor.name),r===``Map``||r===``Set``?Array.from(e):r===``Arguments``||/^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(r)?t(e,n):void 0}}function o(t){var n,r;function i(n` &&
             `,r){try{var o=t[n](r),s=o.value,c=s instanceof e;Promise.resolve(c?s.v:s).then(function(e){if(c){var r=n===``return``&&s.k?n:``next``;if(!s.k||e.done)return i(r,e);e=t[r](e).value}a(!!o.done,e)},funct` &&
             `ion(e){i(``throw``,e)})}catch(e){a(2,e)}}function a(e,t){e===2?n.reject(t):n.resolve({value:t,done:e}),(n=n.next)?i(n.key,n.arg):r=null}this._invoke=function(e,t){return new Promise(function(a,o){var ` &&
             `s={key:e,arg:t,resolve:a,reject:o,next:null};r?r=r.next=s:(n=r=s,i(e,t))})},typeof t.return!=``function``&&(this.return=void 0)}o.prototype[typeof Symbol==``function``&&Symbol.asyncIterator||``@@async` &&
             `Iterator``]=function(){return this},o.prototype.next=function(e){return this._invoke(``next``,e)},o.prototype.throw=function(e){return this._invoke(``throw``,e)},o.prototype.return=function(e){return ` &&
             `this._invoke(``return``,e)};let s=Object.entries,c=Object.keys,l=Object.setPrototypeOf,u=Object.isFrozen,d=Object.getPrototypeOf,f=Object.getOwnPropertyDescriptor,p=Object.freeze,m=Object.seal,h=Objec` &&
             `t.create,g=typeof Reflect<``u``&&Reflect,_=g.apply,ee=g.construct;p||(p=function(e){return e}),m||(m=function(e){return e}),_||(_=function(e,t){var n=[...arguments].slice(2);return e.apply(t,n)}),ee||` &&
             `(ee=function(e){return new e(...[...arguments].slice(1))});let v=D(Array.prototype.forEach),te=D(Array.prototype.lastIndexOf),ne=D(Array.prototype.pop),re=D(Array.prototype.push),ie=D(Array.prototype.` &&
             `slice),ae=D(Array.prototype.splice),y=Array.isArray,oe=O(Set),se=D(Set.prototype.add),ce=D(Set.prototype.has),le=D(Set.prototype.delete),ue=O(Map),de=D(Map.prototype.get),fe=D(Map.prototype.set),b=D(S` &&
             `tring.prototype.toLowerCase),pe=D(String.prototype.toString),me=D(String.prototype.match),he=D(String.prototype.replace),ge=D(String.prototype.indexOf),_e=D(String.prototype.trim),ve=D(Number.prototyp` &&
             `e.toString),ye=D(Boolean.prototype.toString),x=typeof BigInt>``u``?null:D(BigInt.prototype.toString),S=typeof Symbol>``u``?null:D(Symbol.prototype.toString),C=D(Object.prototype.hasOwnProperty),w=D(Ob` &&
             `ject.prototype.toString),be=RegExp.prototype.test,T=function(e,t){return e instanceof RegExp&&(e.lastIndex=0),_(be,e,[t])},E=O(TypeError);function D(e){return function(t){var n=[...arguments].slice(1)` &&
             `;return _(e,t,n)}}function O(e){return function(){return ee(e,[...arguments])}}function k(e,t){let n=arguments.length>2&&arguments[2]!==void 0?arguments[2]:b;if(l&&l(e,null),!y(t))return e;let r=t.len` &&
             `gth;for(;r--;){let i=t[r];if(typeof i==``string``){let e=n(i);e!==i&&(u(t)||(t[r]=e),i=e)}e[i]=!0}return e}function xe(e){for(let t=0;t<e.length;t++)C(e,t)||(e[t]=null);return e}function Se(e){let t=h` &&
             `(null);for(let r of s(e)){var n=i(r,2);let a=n[0],o=n[1];C(e,a)&&(t[a]=y(o)?xe(o):o&&typeof o==``object``&&o.constructor===Object?Se(o):o)}return t}function Ce(e){let t=h(null),n=c(e),r=n.length;for(;` &&
             `r--;)t[n[r]]=e[n[r]];return t}function we(e){switch(typeof e){case``string``:return e;case``number``:return ve(e);case``boolean``:return ye(e);case``bigint``:return x?x(e):``0``;case``symbol``:return ` &&
             `S?S(e):``Symbol()``;case``undefined``:return w(e);case``function``:case``object``:{if(e===null)return w(e);let t=e,n=A(t,``toString``);if(typeof n==``function``){let e=n(t);return typeof e==``string``` &&
             `?e:w(e)}return w(e)}default:return w(e)}}function A(e,t){for(;e!==null;){let n=f(e,t);if(n){if(n.get)return D(n.get);if(typeof n.value==``function``)return D(n.value)}e=d(e)}function n(){return null}r` &&
             `eturn n}function Te(e,t){for(;e!==null;){let n=f(e,t);if(n)return n.get?D(n.get):null;e=d(e)}return null}function Ee(e){if(!e)return!1;try{return T(e,````),!0}catch(e){return!1}}let De=p(``a.abbr.acro` &&
             `nym.address.area.article.aside.audio.b.bdi.bdo.big.blink.blockquote.body.br.button.canvas.caption.center.cite.code.col.colgroup.content.data.datalist.dd.decorator.del.details.dfn.dialog.dir.div.dl.dt.` &&
             `element.em.fieldset.figcaption.figure.font.footer.form.h1.h2.h3.h4.h5.h6.head.header.hgroup.hr.html.i.img.input.ins.kbd.label.legend.li.main.map.mark.marquee.menu.menuitem.meter.nav.nobr.ol.optgroup.o` &&
             `ption.output.p.picture.pre.progress.q.rp.rt.ruby.s.samp.search.section.select.shadow.slot.small.source.spacer.span.strike.strong.style.sub.summary.sup.table.tbody.td.template.textarea.tfoot.th.thead.t` &&
             `ime.tr.track.tt.u.ul.var.video.wbr``.split(``.``)),Oe=p(``svg.a.altglyph.altglyphdef.altglyphitem.animatecolor.animatemotion.animatetransform.circle.clippath.defs.desc.ellipse.filter.font.g.glyph.glyp` &&
             `href.hkern.image.line.lineargradient.marker.mask.metadata.mpath.path.pattern.polygon.polyline.radialgradient.rect.stop.style.switch.symbol.text.textpath.title.tref.tspan.view.vkern``.split(``.``)),ke=` &&
             `p([``feBlend``,``feColorMatrix``,``feComponentTransfer``,``feComposite``,``feConvolveMatrix``,``feDiffuseLighting``,``feDisplacementMap``,``feDistantLight``,``feDropShadow``,``feFlood``,``feFuncA``,``` &&
             `feFuncB``,``feFuncG``,``feFuncR``,``feGaussianBlur``,``feImage``,``feMerge``,``feMergeNode``,``feMorphology``,``feOffset``,``fePointLight``,``feSpecularLighting``,``feSpotLight``,``feTile``,``feTurbul` &&
             `ence``]),Ae=p([``animate``,``color-profile``,``cursor``,``discard``,``font-face``,``font-face-format``,``font-face-name``,``font-face-src``,``font-face-uri``,``foreignobject``,``hatch``,``hatchpath``,` &&
             ```mesh``,``meshgradient``,``meshpatch``,``meshrow``,``missing-glyph``,``script``,``set``,``solidcolor``,``unknown``,``use``]),je=p(``math.menclose.merror.mfenced.mfrac.mglyph.mi.mlabeledtr.mmultiscrip` &&
             `ts.mn.mo.mover.mpadded.mphantom.mroot.mrow.ms.mspace.msqrt.mstyle.msub.msup.msubsup.mtable.mtd.mtext.mtr.munder.munderover.mprescripts``.split(``.``)),Me=p([``maction``,``maligngroup``,``malignmark``,` &&
             ```mlongdiv``,``mscarries``,``mscarry``,``msgroup``,``mstack``,``msline``,``msrow``,``semantics``,``annotation``,``annotation-xml``,``mprescripts``,``none``]),Ne=p([``#text``]),Pe=p(``accept.action.ali` &&
             `gn.alt.autocapitalize.autocomplete.autopictureinpicture.autoplay.background.bgcolor.border.capture.cellpadding.cellspacing.checked.cite.class.clear.color.cols.colspan.command.commandfor.controls.contr` &&
             `olslist.coords.crossorigin.datetime.decoding.default.dir.disabled.disablepictureinpicture.disableremoteplayback.download.draggable.enctype.enterkeyhint.exportparts.face.for.headers.height.hidden.high.` &&
             `href.hreflang.id.inert.inputmode.integrity.ismap.kind.label.lang.list.loading.loop.low.max.maxlength.media.method.min.minlength.multiple.muted.name.nonce.noshade.novalidate.nowrap.open.optimum.part.pa` &&
             `ttern.placeholder.playsinline.popover.popovertarget.popovertargetaction.poster.preload.pubdate.radiogroup.readonly.rel.required.rev.reversed.role.rows.rowspan.spellcheck.scope.selected.shape.size.size` &&
             `s.slot.span.srclang.start.src.srcset.step.style.summary.tabindex.title.translate.type.usemap.valign.value.width.wrap.xmlns``.split(``.``)),Fe=p(``accent-height.accumulate.additive.alignment-baseline.a` &&
             `mplitude.ascent.attributename.attributetype.azimuth.basefrequency.baseline-shift.begin.bias.by.class.clip.clippathunits.clip-path.clip-rule.color.color-interpolation.color-interpolation-filters.color-` &&
             `profile.color-rendering.cx.cy.d.dx.dy.diffuseconstant.direction.display.divisor.dominant-baseline.dur.edgemode.elevation.end.exponent.fill.fill-opacity.fill-rule.filter.filterunits.flood-color.flood-o` &&
             `pacity.font-family.font-size.font-size-adjust.font-stretch.font-style.font-variant.font-weight.fx.fy.g1.g2.glyph-name.glyphref.gradientunits.gradienttransform.height.href.id.image-rendering.in.in2.int` &&
             `ercept.k.k1.k2.k3.k4.kerning.keypoints.keysplines.keytimes.lang.lengthadjust.letter-spacing.kernelmatrix.kernelunitlength.lighting-color.local.marker-end.marker-mid.marker-start.markerheight.markeruni` &&
             `ts.markerwidth.maskcontentunits.maskunits.max.mask.mask-type.media.method.mode.min.name.numoctaves.offset.operator.opacity.order.orient.orientation.origin.overflow.paint-order.path.pathlength.patternc` &&
             `ontentunits.patterntransform.patternunits.pointer-events.points.preservealpha.preserveaspectratio.primitiveunits.r.rx.ry.radius.refx.refy.repeatcount.repeatdur.restart.result.rotate.scale.seed.shape-r` &&
             `endering.slope.specularconstant.specularexponent.spreadmethod.startoffset.stddeviation.stitchtiles.stop-color.stop-opacity.stroke-dasharray.stroke-dashoffset.stroke-linecap.stroke-linejoin.stroke-mite` &&
             `rlimit.stroke-opacity.stroke.stroke-width.style.surfacescale.systemlanguage.tabindex.tablevalues.targetx.targety.transform.transform-origin.text-anchor.text-decoration.text-orientation.text-rendering.` &&
             `textlength.type.u1.u2.unicode.values.vector-effect.viewbox.visibility.version.vert-adv-y.vert-origin-x.vert-origin-y.width.word-spacing.wrap.writing-mode.xchannelselector.ychannelselector.x.x1.x2.xmln` &&
             `s.y.y1.y2.z.zoomandpan``.split(``.``)),Ie=p(``accent.accentunder.align.bevelled.close.columnalign.columnlines.columnspacing.columnspan.denomalign.depth.dir.display.displaystyle.encoding.fence.frame.he` &&
             `ight.href.id.largeop.length.linethickness.lquote.lspace.mathbackground.mathcolor.mathsize.mathvariant.maxsize.minsize.movablelimits.notation.numalign.open.rowalign.rowlines.rowspacing.rowspan.rspace.r` &&
             `quote.scriptlevel.scriptminsize.scriptsizemultiplier.selection.separator.separators.stretchy.subscriptshift.supscriptshift.symmetric.voffset.width.xmlns``.split(``.``)),Le=p([``xlink:href``,``xml:id``` &&
             `,``xlink:title``,``xml:space``,``xmlns:xlink``]),Re=m(/{{[\w\W]*|^[\w\W]*}}/g),ze=m(/<%[\w\W]*|^[\w\W]*%>/g),Be=m(/\${[\w\W]*/g),Ve=m(/{{|}}|\${|<%|%>/),He=m(/[^\t\n\f\r ]/),Ue=m(/\u0000/g),We=m(/^dat` &&
             `a-[\-\w.\u00B7-\uFFFF]+$/),Ge=m(/^aria-[\-\w]+$/),Ke=m(/^(?:(?:(?:f|ht)tps?|mailto|tel|callto|sms|cid|xmpp|matrix):|[^a-z]|[a-z+.\-]+(?:[^a-z+.\-:]|$))/i),qe=m(/^(?:\w+script|data):/i),Je=m(/[\u0000-\` &&
             `u0020\u00A0\u1680\u180E\u2000-\u2029\u205F\u3000]/g),Ye=m(/^html$/i),Xe=m(/^[a-z][.\w]*(-[.\w]+)+$/i),Ze=m(/<[/\w!]/g),Qe=m(/<[/\w]/g),$e=m(/<[/\w]|^-?>|--!?>|<!-$/g),et=m(/<\/no(script|embed|frames)/` &&
             `i),tt=m(/\/>/i),nt=m(/((--!?|])>)|<\/(style|script|title|xmp|textarea|noscript|iframe|noembed|noframes)/i),rt=m(/^[\r\n\t ]+/),j={element:1,text:3,processingInstruction:7,comment:8,document:9,document` &&
             `Fragment:11},it=p(k({},[``style``,``script``,``xmp``,``iframe``,``noembed``,``noframes``,``plaintext``,``noscript``])),at=p(k({},[``textarea``,``title``])),ot=p(k({},[``area``,``base``,``basefont``,``` &&
             `bgsound``,``br``,``col``,``embed``,``frame``,``hr``,``img``,``input``,``keygen``,``link``,``meta``,``param``,``source``,``track``,``wbr``])),st=function(){return typeof window>``u``?null:window},ct=fu` &&
             `nction(e,t){if(typeof e!=``object``||typeof e.createPolicy!=``function``)return null;let n=null,r=``data-tt-policy-suffix``;t&&t.hasAttribute(r)&&(n=t.getAttribute(r));let i=``dompurify``+(n?``#``+n:` &&
             `````);try{return e.createPolicy(i,{createHTML(e){return e},createScriptURL(e){return e}})}catch(e){return console.warn(``TrustedTypes policy ``+i+`` could not be created.``),null}},lt=function(){retur` &&
             `n{afterSanitizeAttributes:[],afterSanitizeElements:[],afterSanitizeShadowDOM:[],beforeSanitizeAttributes:[],beforeSanitizeElements:[],beforeSanitizeShadowDOM:[],uponSanitizeAttribute:[],uponSanitizeEl` &&
             `ement:[],uponSanitizeShadowNode:[]}},M=function(e,t,n,r){return C(e,t)&&y(e[t])?k(r.base?Ce(r.base):{},e[t],r.transform):n},ut=function(e,t,n){let r=C(e,t)?e[t]:void 0;return r&&typeof r==``object``?S` &&
             `e(r):n};function dt(){let e=arguments.length>0&&arguments[0]!==void 0?arguments[0]:st(),t=e=>dt(e);if(t.version=``3.5.1``,t.removed=[],!e||!e.document||e.document.nodeType!==j.document||!e.Element)ret` &&
             `urn t.isSupported=!1,t;let n=e.document,r=n,i=r.currentScript,a=e.HTMLTemplateElement,o=e.Node,c=e.Element,l=e.NodeFilter,u=e.DOMParser,d=e.MutationObserver,f=e.trustedTypes,g=c.prototype,_=A(g,``remo` &&
             `ve``),ee=A(g,``removeChild``),ve=A(g,``removeAttributeNode``),ye=A(g,``nextSibling``),x=A(g,``childNodes``),S=A(g,``parentNode``),w=A(g,``shadowRoot``),be=A(g,``attributes``),D=o&&o.prototype?A(o.prot` &&
             `otype,``nodeType``):null,O=o&&o.prototype?A(o.prototype,``nodeName``):null,xe=o&&o.prototype?A(o.prototype,``ownerDocument``):null,N=function(e){return D?D(e):e.nodeType},P=function(e){return O?O(e):e` &&
             `.nodeName},ft=Te(g,``namespaceURI``),pt=function(e){return ft?ft(e):e.namespaceURI},mt=function(e){return N(e)===j.element?be(e):null};if(typeof a==``function``){let e=n.createElement(``template``);e.` &&
             `content&&e.content.ownerDocument&&(n=e.content.ownerDocument)}let F,I=````,ht,gt=!1,_t=0,vt=function(){if(_t>0)throw E(``A configured TRUSTED_TYPES_POLICY callback (createHTML or createScriptURL) must` &&
             ` not call DOMPurify.sanitize, as that causes infinite recursion. Do not pass a policy whose callbacks wrap DOMPurify as TRUSTED_TYPES_POLICY; see the "DOMPurify and Trusted Types" section of the READM` &&
             `E.``)},yt=function(e){vt(),_t++;try{return F.createHTML(e)}finally{_t--}},bt=function(e){return F&&Zt?yt(e):e},xt=function(e){vt(),_t++;try{return F.createScriptURL(e)}finally{_t--}},St=function(){ret` &&
             `urn gt||(ht=ct(f,i),gt=!0),ht},Ct=n,wt=Ct.implementation,Tt=Ct.createNodeIterator,Et=Ct.createDocumentFragment,Dt=Ct.getElementsByTagName,Ot=r.importNode,L=lt();t.isSupported=typeof s==``function``&&t` &&
             `ypeof S==``function``&&wt&&wt.createHTMLDocument!==void 0;let kt=Re,At=ze,jt=Be,Mt=We,Nt=Ge,Pt=qe,Ft=Je,It=Xe,Lt=Ke,R=null,Rt=k({},[...De,...Oe,...ke,...je,...Ne]),z=null,zt=k({},[...Pe,...Fe,...Ie,..` &&
             `.Le]),B=null,Bt=null,Vt=null,V=Object.seal(h(null,{tagCheck:{writable:!0,configurable:!1,enumerable:!0,value:null},attributeCheck:{writable:!0,configurable:!1,enumerable:!0,value:null}})),Ht=!0,Ut=!0,`.
    result = result &&
             `Wt=!1,Gt=!0,H=!1,U=!0,W=!1,Kt=!1,qt=null,Jt=null,Yt=!1,G=!1,Xt=!1,Zt=!1,Qt=!0,$t=!1,en=``user-content-``,tn=!0,nn=!1,K=null,q=null,J=!1,Y=null,rn=k({},``annotation-xml.audio.colgroup.desc.foreignobjec` &&
             `t.head.iframe.math.mi.mn.mo.ms.mtext.noembed.noframes.noscript.plaintext.script.selectedcontent.style.svg.template.thead.title.video.xmp``.split(``.``)),an=null,on=k({},[``audio``,``video``,``img``,``` &&
             `source``,``image``,``track``]),sn=null,cn=k({},[``alt``,``class``,``for``,``id``,``label``,``name``,``pattern``,``placeholder``,``role``,``summary``,``title``,``value``,``style``,``xmlns``]),ln=``http` &&
             `://www.w3.org/1998/Math/MathML``,un=``http://www.w3.org/2000/svg``,X=``http://www.w3.org/1999/xhtml``,dn=X,fn=!1,pn=null,mn=k({},[ln,un,X],pe),hn=p(k({},[``mi``,``mo``,``mn``,``ms``,``mtext``])),gn=nu` &&
             `ll,_n=p(k({},[``annotation-xml``])),vn=null,yn=p(h(null)),bn=k({},[``title``,``style``,``font``,``a``,``script``]),xn=null,Sn=[``application/xhtml+xml``,``text/html``],Z=null,Cn=null,wn=null,Tn=n.crea` &&
             `teElement(``form``),En=function(e){return e instanceof RegExp||e instanceof Function},Dn=function(){let e=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{};e&&typeof e==``object``||(e={}),e=Se` &&
             `(e),xn=Sn.indexOf(e.PARSER_MEDIA_TYPE)===-1?``text/html``:e.PARSER_MEDIA_TYPE,Z=xn===``application/xhtml+xml``?pe:b,R=M(e,``ALLOWED_TAGS``,Rt,{transform:Z}),z=M(e,``ALLOWED_ATTR``,zt,{transform:Z}),pn` &&
             `=M(e,``ALLOWED_NAMESPACES``,mn,{transform:pe}),sn=M(e,``ADD_URI_SAFE_ATTR``,cn,{transform:Z,base:cn}),an=M(e,``ADD_DATA_URI_TAGS``,on,{transform:Z,base:on}),Y=M(e,``FORBID_CONTENTS``,rn,{transform:Z})` &&
             `,Bt=M(e,``FORBID_TAGS``,h(null),{transform:Z}),Vt=M(e,``FORBID_ATTR``,h(null),{transform:Z}),J=C(e,``USE_PROFILES``)?e.USE_PROFILES&&typeof e.USE_PROFILES==``object``?Se(e.USE_PROFILES):e.USE_PROFILES` &&
             `:!1,Ht=e.ALLOW_ARIA_ATTR!==!1,Ut=e.ALLOW_DATA_ATTR!==!1,Wt=e.ALLOW_UNKNOWN_PROTOCOLS||!1,Gt=e.ALLOW_SELF_CLOSE_IN_ATTR!==!1,H=e.SAFE_FOR_TEMPLATES||!1,U=e.SAFE_FOR_XML!==!1,W=e.WHOLE_DOCUMENT||!1,G=e.` &&
             `RETURN_DOM||!1,Xt=e.RETURN_DOM_FRAGMENT||!1,Zt=e.RETURN_TRUSTED_TYPE||!1,Yt=e.FORCE_BODY||!1,Qt=e.SANITIZE_DOM!==!1,$t=e.SANITIZE_NAMED_PROPS||!1,tn=e.KEEP_CONTENT!==!1,nn=e.IN_PLACE||!1,Lt=Ee(e.ALLOW` &&
             `ED_URI_REGEXP)?e.ALLOWED_URI_REGEXP:Ke,dn=typeof e.NAMESPACE==``string``?e.NAMESPACE:X,gn=ut(e,``MATHML_TEXT_INTEGRATION_POINTS``,hn),vn=ut(e,``HTML_INTEGRATION_POINTS``,_n);let t=ut(e,``CUSTOM_ELEMEN` &&
             `T_HANDLING``,yn);if(B=h(null),C(t,``tagNameCheck``)&&En(t.tagNameCheck)&&(B.tagNameCheck=t.tagNameCheck),C(t,``attributeNameCheck``)&&En(t.attributeNameCheck)&&(B.attributeNameCheck=t.attributeNameChe` &&
             `ck),C(t,``allowCustomizedBuiltInElements``)&&typeof t.allowCustomizedBuiltInElements==``boolean``&&(B.allowCustomizedBuiltInElements=t.allowCustomizedBuiltInElements),m(B),H&&(Ut=!1),Xt&&(G=!0),J&&((C` &&
             `(e,``ALLOWED_TAGS``)||C(e,``ALLOWED_ATTR``))&&typeof console<``u``&&typeof console.warn==``function``&&console.warn(``DOMPurify: USE_PROFILES overrides ALLOWED_TAGS and ALLOWED_ATTR. Do not use these ` &&
             `options together.``),R=k({},Ne),z=h(null),J.html===!0&&(k(R,De),k(z,Pe)),J.svg===!0&&(k(R,Oe),k(z,Fe),k(z,Le)),J.svgFilters===!0&&(k(R,ke),k(z,Fe),k(z,Le)),J.mathMl===!0&&(k(R,je),k(z,Ie),k(z,Le))),V.` &&
             `tagCheck=null,V.attributeCheck=null,C(e,``ADD_TAGS``)&&(typeof e.ADD_TAGS==``function``?V.tagCheck=e.ADD_TAGS:y(e.ADD_TAGS)&&(R===Rt&&(R=Ce(R)),k(R,e.ADD_TAGS,Z))),C(e,``ADD_ATTR``)&&(typeof e.ADD_ATT` &&
             `R==``function``?V.attributeCheck=e.ADD_ATTR:y(e.ADD_ATTR)&&(z===zt&&(z=Ce(z)),k(z,e.ADD_ATTR,Z))),C(e,``ADD_FORBID_CONTENTS``)&&y(e.ADD_FORBID_CONTENTS)&&(Y===rn&&(Y=Ce(Y)),k(Y,e.ADD_FORBID_CONTENTS,Z` &&
             `)),tn&&(R[``#text``]=!0),W&&k(R,[``html``,``head``,``body``]),R.table&&(R.tbody=!0,delete Bt.tbody),e.TRUSTED_TYPES_POLICY){if(typeof e.TRUSTED_TYPES_POLICY.createHTML!=``function``)throw E(``TRUSTED_` &&
             `TYPES_POLICY configuration option must provide a "createHTML" hook.``);if(typeof e.TRUSTED_TYPES_POLICY.createScriptURL!=``function``)throw E(``TRUSTED_TYPES_POLICY configuration option must provide a` &&
             ` "createScriptURL" hook.``);let t=F;F=e.TRUSTED_TYPES_POLICY;try{I=yt(````)}catch(e){throw F=t,e}}else e.TRUSTED_TYPES_POLICY===null?(F=void 0,I=````):(F===void 0&&(F=St()),F&&typeof I==``string``&&(I` &&
             `=yt(````)));Cn=p(e)},On=k({},[...Oe,...ke,...Ae]),kn=k({},[...je,...Me]),An=function(e,t,n){return t===X?e===``svg``:t===ln?e===``svg``&&(n===``annotation-xml``||gn[n]):!!On[e]},jn=function(e,t,n){ret` &&
             `urn t===X?e===``math``:t===un?e===``math``&&vn[n]:!!kn[e]},Mn=function(e,t,n){return t===un&&!vn[n]||t===ln&&!gn[n]?!1:!kn[e]&&(bn[e]||!On[e])},Nn=function(e){let t=pt(e),n=b(P(e)),r=S(e),i=dn,a=``tem` &&
             `plate``;return r&&N(r)===j.element&&(i=pt(r),a=b(P(r))),pn[t]?t===un?An(n,i,a):t===ln?jn(n,i,a):t===X?Mn(n,i,a):xn===``application/xhtml+xml``:!1},Q=function(e){re(t.removed,{element:e}),Yn(e);try{S(e` &&
             `).removeChild(e)}catch(t){if(_(e),!S(e))throw E(``a node selected for removal could not be detached from its tree and cannot be safely returned; refusing to sanitize in place``)}},Pn=function(e,t,n){t` &&
             `ry{ve(e,t)}catch(t){try{e.removeAttribute(n)}catch(e){}}},Fn=function(e){zn(e);let t=x(e);t&&v(ie(t),t=>{try{ee(e,t)}catch(e){}}),N(e)===j.element&&Ln(e,!1)},In=function(e,n,r){if(!r)try{r=n.getAttrib` &&
             `uteNode(e)}catch(e){r=null}if(re(t.removed,{attribute:r||null,from:n}),r)Pn(n,r,e);else try{n.removeAttribute(e)}catch(e){}if(e===``is``){if(G||Xt)try{Q(n)}catch(e){}else try{n.setAttribute(e,````)}ca` &&
             `tch(e){}}},Ln=function(e,t){let n=be(e);if(n)for(let r=n.length-1;r>=0;--r){let i=n[r],a=i&&i.name;typeof a==``string``&&!(t&&z[Z(a)])&&Pn(e,i,a)}},Rn=function(e,t){let n=arguments.length>2&&arguments` &&
             `[2]!==void 0&&arguments[2],r=[e];for(;r.length>0;){let e=r.pop();if(t(e)===!1)continue;if(n&&N(e)===j.element){let t=w(e);sr(t)&&r.push(t)}let i=x(e);if(i)for(let e=i.length-1;e>=0;--e)r.push(i[e])}},` &&
             `zn=function(e){Rn(e,e=>{N(e)===j.element&&Ln(e,!0)})},Bn=function(e){let t=[];return Rn(e,e=>{t.push(e)},!0),t},Vn=function(e){let t=null;return d&&v(e,e=>{N(e)===j.element&&Z(P(e))===``selectedconten` &&
             `t``&&(t=t||new d(()=>void 0),t.observe(e,{childList:!0}))}),t},Hn=function(e){v(e.takeRecords(),e=>{v(e.addedNodes,zn),v(e.removedNodes,zn)}),e.disconnect()},Un=function(e,t){let n=oe();v(Bn(e),e=>{N(` &&
             `e)===j.element&&se(n,e)}),v(t,e=>{N(e)===j.element&&!ce(n,e)&&Ln(e,!0)})},Wn=function(e,n){let r=!1;return v(t.removed,t=>{t.element&&(r=r||t.element===e,zn(t.element))}),Un(e,n),r},Gn=function(e,t){F` &&
             `n(e),Wn(e,t)},Kn=function(e,t){let n=K,r=null,i=()=>(r||(r=oe(),v(t,e=>{se(r,e)})),r);for(let t=0;;t++){let r=Bn(e),a=[e],o=!1;if(v(r,e=>{N(e)===j.documentFragment?re(a,e):!o&&!ce(n,e)&&(o=ce(i(),e))}` &&
             `),!o)return;if(t>=8)throw E(``the tree kept changing during in-place sanitization; refusing to return it``);v(a,(t,n)=>{qn(t,n>0,e,i())})}},qn=function(e,t,n,r){let i=$n(e),a;for(;a=i.nextNode();)ce(r` &&
             `,a)&&!ce(K,a)&&(t&&$(L.uponSanitizeShadowNode,a,null),Cr(a,n))},Jn=function(e){if(!K)return;se(K,e);let t=de(q,e);if(t!==void 0){if(t>=8)throw E(``the tree kept changing during in-place sanitization; ` &&
             `refusing to return it``);fe(q,e,t+1)}},Yn=function(e){K&&(le(K,e),de(q,e)===void 0&&fe(q,e,0))},Xn=function(e,t){return U?e===``patchsrc``||e===``for``&&t!==``label``&&t!==``output``:!1},Zn=function(e` &&
             `){U&&Rn(e,e=>{let t=N(e);if(t===j.processingInstruction||t===j.comment&&T(Qe,e.data)){try{_(e)}catch(e){}return!1}if(t===j.element){let t=e,n=Z(P(e));try{t.hasAttribute&&t.hasAttribute(``patchsrc``)&&` &&
             `t.removeAttribute(``patchsrc``),t.hasAttribute&&t.hasAttribute(``for``)&&Xn(``for``,n)&&t.removeAttribute(``for``)}catch(e){}}return!0})},Qn=function(e){let t=null,r=null;if(Yt)e=``<remove></remove>``` &&
             `+e;else{let t=me(e,rt);r=t&&t[0]}xn===``application/xhtml+xml``&&dn===X&&(e=``<html xmlns="http://www.w3.org/1999/xhtml"><head></head><body>``+e+``</body></html>``);let i=F?yt(e):e;if(dn===X)try{t=(ne` &&
             `w u).parseFromString(i,xn)}catch(e){}if(!t||!t.documentElement){t=wt.createDocument(dn,``template``,null);try{t.documentElement.innerHTML=fn?I:i}catch(e){}}let a=t.body||t.documentElement;return e&&r&` &&
             `&a.insertBefore(n.createTextNode(r),a.childNodes[0]||null),dn===X?Dt.call(t,W?``html``:``body``)[0]:W?t.documentElement:a},$n=function(e){let t=arguments.length>1&&arguments[1]!==void 0&&arguments[1],` &&
             `n=xe?xe(e):e.ownerDocument;return Tt.call(n||e,e,(t?0:l.SHOW_ELEMENT)|l.SHOW_COMMENT|l.SHOW_TEXT|l.SHOW_PROCESSING_INSTRUCTION|l.SHOW_CDATA_SECTION,null)},er=function(e){return e=he(e,kt,`` ``),e=he(e` &&
             `,At,`` ``),e=he(e,jt,`` ``),e},tr=function(e){var t;ir(e);let n=(t=e.querySelectorAll)==null?void 0:t.call(e,``template``);n&&v(n,e=>{sr(e.content)&&tr(e.content)})},nr=k({},[``caption``,``colgroup``,` &&
             ```col``,``thead``,``tbody``,``tfoot``,``tr``,``td``,``th``,``style``,``script``,``template``]),rr=function(e){var t;if(xn===``application/xhtml+xml``)return;let n=(t=e.querySelectorAll)==null?void 0:t` &&
             `.call(e,``table,tbody,thead,tfoot,tr,colgroup``);n&&n.length!==0&&v(n,t=>{v(ie(x(t)),n=>{let r=N(n);if(!(r===j.text?T(He,n.data):r===j.element&&!nr[b(P(n))]))return;let i=t;for(;i&&b(P(i))!==``table``` &&
             `;)i=i===e?null:S(i);let a=i&&i!==e?S(i):null;if(a)try{a.insertBefore(n,i)}catch(e){}})})},ir=function(e){rr(e),e.normalize();let t=$n(e,!0),n=null,r=t.nextNode();for(;r;){let e=r.data;if(T(Ue,e)&&(e=h` &&
             `e(e,Ue,````),r.data=e),T(Ve,e)&&(e=er(e),r.data=e),e&&N(r)===j.text){if(n){let t=n.data,r=t[t.length-1]+e[0];T(Ve,r)&&(n.data=er(t+e[0]))}n=r}r=t.nextNode()}},ar=function(e){let t=O?O(e):null;return t` &&
             `ypeof t!=``string``||Z(t)!==``form``?!1:typeof e.nodeName!=``string``||typeof e.textContent!=``string``||typeof e.removeChild!=``function``||e.attributes!==be(e)||typeof e.removeAttribute!=``function` &&
             ```||typeof e.removeAttributeNode!=``function``||typeof e.getAttributeNode!=``function``||typeof e.setAttribute!=``function``||typeof e.namespaceURI!=``string``||typeof e.insertBefore!=``function``||ty` &&
             `peof e.hasChildNodes!=``function``||e.nodeType!==D(e)||e.childNodes!==x(e)},or=function(e){if(!D||typeof e!=``object``||!e)return null;try{let t=D(e);return typeof t==``number``?t:null}catch(e){return` &&
             ` null}},sr=function(e){return or(e)===j.documentFragment},cr=function(e){return or(e)!==null};function $(e,n,r){e.length!==0&&v(e,e=>{e.call(t,n,r,Cn)})}let lr=function(e,t){let n=!!ot[t],r=!!it[t];re` &&
             `turn!n&&!r&&!at[t]||pt(e)!==X?!1:n?e.hasChildNodes():cr(e.firstElementChild)?!0:r&&typeof e.textContent==``string``&&T(Ze,e.textContent)},ur=function(e,t,n,r){return!!(U&&n===j.element&&(t!==``body``|` &&
             `|S(e)!==r)&&e.hasChildNodes()&&!cr(e.firstElementChild)&&T(Ze,e.textContent)&&T(Ze,e.innerHTML)||U&&n===j.element&&lr(e,t)||n===j.processingInstruction||U&&n===j.comment&&T($e,e.data))},dr=function(e,` &&
             `t){return e instanceof RegExp?T(e,t):e instanceof Function&&!!e(t,...[...arguments].slice(2))},fr=function(e,t,n){if(!Bt[t]&&vr(t)&&dr(B.tagNameCheck,t))return!1;if(tn&&!Y[t]&&!Y[b(t)]){let t=S(e),r=x` &&
             `(e);if(r&&t&&e!==n){let n=r.length;for(let i=n-1;i>=0;--i)t.insertBefore(r[i],ye(e))}}return Q(e),!0},pr=function(e,t,n,r){return e.length===0?t:t===n||t===r?Ce(t):t},mr=function(e,t){return e===t||S(` &&
             `e)!==null?!1:(nn&&zn(e),Yn(e),!0)},hr=function(e,n){if(Jn(e),$(L.beforeSanitizeElements,e,null),mr(e,n))return!0;if(ar(e))return Q(e),!0;let r=Z(P(e)),i=N(e);if(R=pr(L.uponSanitizeElement,R,Rt,qt),$(L` &&
             `.uponSanitizeElement,e,{tagName:r,allowedTags:R}),mr(e,n))return!0;if(ur(e,r,i,n))return Q(e),!0;if((Bt[r]||!(V.tagCheck instanceof Function&&V.tagCheck(r))&&!R[r])&&fr(e,r,n))return!0;if(i===j.elemen` &&
             `t&&!Nn(e)||(r===``noscript``||r===``noembed``||r===``noframes``)&&T(et,e.innerHTML))return Q(e),!0;if(H&&i===j.text){let n=e.textContent,r=er(n);n!==r&&(re(t.removed,{element:e.cloneNode()}),e.textCon` &&
             `tent=r)}return $(L.afterSanitizeElements,e,null),mr(e,n)},gr=function(e,t,r){if(Vt[t]||Xn(t,e)||Qt&&(t===``id``||t===``name``)&&(r in n||r in Tn))return!1;let i=z[t]||V.attributeCheck instanceof Funct` &&
             `ion&&V.attributeCheck(t,e);if(Ut&&T(Mt,t)||Ht&&T(Nt,t))return!0;if(!i)return vr(e)&&dr(B.tagNameCheck,e)&&dr(B.attributeNameCheck,t,e)||t===``is``&&B.allowCustomizedBuiltInElements&&dr(B.tagNameCheck,` &&
             `r);if(sn[t])return!0;let a=he(r,Ft,````);return T(Lt,a)||(t===``src``||t===``xlink:href``||t===``href``)&&e!==``script``&&ge(r,``data:``)===0&&an[e]||Wt&&!T(Pt,a)?!0:!r},_r=k({},[``annotation-xml``,``` &&
             `color-profile``,``font-face``,``font-face-format``,``font-face-name``,``font-face-src``,``font-face-uri``,``missing-glyph``]),vr=function(e){return!_r[b(e)]&&T(It,e)},yr=function(e,t,n,r){if(F&&typeof` &&
             ` f==``object``&&typeof f.getAttributeType==``function``&&!n)switch(f.getAttributeType(e,t)){case``TrustedHTML``:return yt(r);case``TrustedScriptURL``:return xt(r)}return r},br=function(e,t,n,r){try{re` &&
             `turn n?e.setAttributeNS(n,t,r):e.setAttribute(t,r),!ar(e)||(Q(e),!1)}catch(n){return In(t,e),!1}},xr=function(e,t){return U&&T(nt,t)?!0:b(e)===``attributename``&&ge(t,``href``)!==-1},Sr=function(e,n){` &&
             `if($(L.beforeSanitizeAttributes,e,null),mr(e,n))return;let r=mt(e);if(!r||ar(e))return;z=pr(L.uponSanitizeAttribute,z,zt,Jt);let i={attrName:````,attrValue:````,keepAttr:!0,allowedAttributes:z,forceKe` &&
             `epAttr:void 0},a=r.length,o=Z(P(e));for(;a--;){let n=r[a];if(!n)continue;let s=n.name,c=n.namespaceURI,l=n.value,u=Z(s),d=l,f=s===``value``?d:_e(d),p=!1;i.attrName=u,i.attrValue=f,i.keepAttr=!0,i.forc` &&
             `eKeepAttr=void 0,$(L.uponSanitizeAttribute,e,i),f=i.attrValue,$t&&(u===``id``||u===``name``)&&ge(f,en)!==0&&(In(s,e,n),f=en+f,p=!0),xr(s,f)?In(s,e,n):i.forceKeepAttr||(i.keepAttr?!Gt&&T(tt,f)?In(s,e,n` &&
             `):(H&&(f=er(f)),gr(o,u,f)?(f=yr(o,u,c,f),f!==d&&br(e,s,c,f)&&p&&ne(t.removed)):In(s,e,n)):In(s,e,n))}$(L.afterSanitizeAttributes,e,null),mr(e,n)},Cr=function(e,t){hr(e,t),Sr(e,t),sr(e.content)&&wr(e.c` &&
             `ontent)},wr=function(e){let t=null,n=$n(e);for($(L.beforeSanitizeShadowDOM,e,null);t=n.nextNode();)if($(L.uponSanitizeShadowNode,t,null),Cr(t,e),N(t)===j.element){let e=w(t);sr(e)&&(Tr(e),wr(e))}H&&ir` &&
             `(e),$(L.afterSanitizeShadowDOM,e,null)},Tr=function(e){let t=[{node:e,shadow:null}];for(;t.length>0;){let e=t.pop();if(e.shadow){wr(e.shadow);continue}let n=e.node,r=N(n)===j.element,i=x(n);if(i)for(l` &&
             `et e=i.length-1;e>=0;--e)t.push({node:i[e],shadow:null});if(r){let e=O?O(n):null;if(typeof e==``string``&&Z(e)===``template``){let e=n.content;sr(e)&&t.push({node:e,shadow:null})}}if(r){let e=w(n);sr(` &&
             `e)&&t.push({node:null,shadow:e},{node:e,shadow:null})}}},Er=function(e){let n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{},i=null,a=null,o=null,s=null;if(fn=!e,fn&&(e=``\x3c!--\x3e``),typ` &&
             `eof e!=``string``&&!cr(e)&&(e=we(e),typeof e!=``string``))throw E(``dirty is not a string, aborting``);if(!t.isSupported)return e;Kt?(R=qt,z=Jt):Dn(n),wn=Cn,t.removed=[];let c=nn&&typeof e!=``string``` &&
             `&&cr(e),l=[],u=K,d=q;if(c){Zn(e),l=Bn(e);let t=P(e);if(typeof t==``string``){let n=Z(t);if(!R[n]||Bt[n])throw Gn(e,l),E(``root node is forbidden and cannot be sanitized in-place``)}if(ar(e))throw Gn(e` &&
             `,l),E(``root node is clobbered and cannot be sanitized in-place``);K=oe(),q=ue()}else if(cr(e)){i=Qn(``\x3c!----\x3e``);let t=i.ownerDocument;a=t.importNode(e,!0);let n=a.nodeType===j.element&&pt(a)==` &&
             `=X;n&&t.body&&a.nodeName===``BODY``?(t.documentElement.replaceChild(a,t.body),i=a):n&&a.nodeName===``HTML``?(t.replaceChild(a,t.documentElement),i=a):i.appendChild(a),Tr(i)}else{if(!G&&!H&&!W&&e.index` &&
             `Of(``<``)===-1)return bt(e);if(i=Qn(e),!i)return G?null:Zt?I:````}i&&Yt&&Q(i.firstChild);let f=c?e:i,p=null;try{c&&(p=Vn(l),Tr(e));let t=$n(f);for(;o=t.nextNode();)Cr(o,f);c&&Kn(e,l)}catch(t){throw c&` &&
             `&Gn(e,l),t}finally{p&&Hn(p),K=u,q=d}if(c){if(Wn(e,l))throw E(``a node selected for removal could not be safely returned; refusing to sanitize in place``);return H&&tr(e),e}if(G){if(H&&tr(i),Xt)for(s=E` &&
             `t.call(i.ownerDocument);i.firstChild;)s.appendChild(i.firstChild);else s=i;return(z.shadowroot||z.shadowrootmode)&&(s=Ot.call(r,s,!0)),s}H&&ir(i);let m=W?i.outerHTML:i.innerHTML;return W&&R[``!doctype`.
    result = result &&
             ```]&&i.ownerDocument&&i.ownerDocument.doctype&&i.ownerDocument.doctype.name&&T(Ye,i.ownerDocument.doctype.name)&&(m=``<!DOCTYPE ``+i.ownerDocument.doctype.name+``>\n``+m),bt(m)};return t.sanitize=func` &&
             `tion(e){let n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{},r=wn,i=R,a=z,o=t.removed;wn=null;try{return Er(e,n)}finally{wn=r,r&&(Kt||Dn(r),R=i,z=a,t.removed=o)}},t.setConfig=function(){let` &&
             ` e=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{};Dn(e),Kt=!0,qt=R,Jt=z},t.clearConfig=function(){Cn=null,Kt=!1,qt=null,Jt=null,F=ht,I=````},t.isValidAttribute=function(e,t,n){Cn||Dn({});le` &&
             `t r=Z(e),i=Z(t);return typeof n==``string``&&(xr(t,n)||!Gt&&T(tt,n))?!1:gr(r,i,n)},t.addHook=function(e,t){typeof t==``function``&&C(L,e)&&re(L[e],t)},t.removeHook=function(e,t){if(C(L,e)){if(t!==void` &&
             ` 0){let n=te(L[e],t);return n===-1?void 0:ae(L[e],n,1)[0]}return ne(L[e])}},t.removeHooks=function(e){C(L,e)&&(L[e]=[])},t.removeAllHooks=function(){L=lt()},t}return dt()});` && |\n|.

  ENDMETHOD.

ENDCLASS.
