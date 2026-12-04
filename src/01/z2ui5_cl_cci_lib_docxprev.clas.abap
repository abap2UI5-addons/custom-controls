* =====================================================================
* GENERATED FILE - DO NOT EDIT
* lib/docx_preview.js - docx-preview@0.4.1 dist/docx-preview.min.js
* Licence: Apache-2.0 - the text is in LICENSES-THIRD-PARTY.txt of
* abap2UI5-addons/custom-controls.
* A terser print of the published file, without comments and layout.
* Served as z2ui5-name=lib/docx_preview.js, hash 65152ab1dfc60f31.
*
* The copyright notices and licence texts of what this file carries:
*
* ============================================================================
* docx-preview 0.4.1  -  Apache-2.0
*
* ============================================================================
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
*       boilerplate notice, with the fields enclosed by brackets "{}"
*       replaced with your own identifying information. (Don't include
*       the brackets!)  The text should be enclosed in the appropriate
*       comment syntax for the file format. We also recommend that a
*       file or class name and description of purpose be included on the
*       same "printed page" as the copyright notice for easier
*       identification within third-party archives.
*
*    Copyright (c) 2016-2023 Volodymyr Baydalka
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
CLASS z2ui5_cl_cci_lib_docxprev DEFINITION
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


CLASS z2ui5_cl_cci_lib_docxprev IMPLEMENTATION.

  METHOD get.

    result = part_01( ).

  ENDMETHOD.

  METHOD part_01.

    result = `/*! docx-preview 0.4.1 - Apache-2.0` && |\n| &&
             ` * copyright notice that is included in or attached to the work` && |\n| &&
             ` * copyright license to reproduce, prepare Derivative Works of,` && |\n| &&
             ` * (c) You must retain, in the Source form of any Derivative Works` && |\n| &&
             ` * Copyright (c) 2016-2023 Volodymyr Baydalka` && |\n| &&
             ` * The licence texts: the header of the ABAP class that serves this file, and` && |\n| &&
             ` * LICENSES-THIRD-PARTY.txt of https://github.com/abap2UI5-addons/custom-controls */` && |\n| &&
             `!function(e,t){"object"==typeof exports&&"undefined"!=typeof module?t(exports,require("jszip")):"function"==typeof define&&define.amd?define(["exports","jszip"],t):t((e="undefined"!=typeof globalThis?` &&
             `globalThis:e||self).docx={},e.JSZip)}(this,function(e,t){"use strict";var r;function a(e){return/^[^"'].*\s.*[^"']$/.test(e)?``'${e}'``:e}function s(e){let t=e.lastIndexOf("/")+1;return[0==t?"":e.subs` &&
             `tring(0,t),0==t?e:e.substring(t)]}function n(e,t){try{const r="http://docx/";return new URL(e,r+t).toString().substring(r.length)}catch{return``${t}${e}``}}function l(e,t){return e.reduce((e,r)=>(e[t(` &&
             `r)]=r,e),{})}function o(e){return e&&"object"==typeof e&&!Array.isArray(e)}function i(e){return"string"==typeof e||e instanceof String}function c(e,...t){if(!t.length)return e;const r=t.shift();if(o(e` &&
             `)&&o(r))for(const t in r)if(o(r[t])){c(e[t]??(e[t]={}),r[t])}else e[t]=r[t];return c(e,...t)}function h(e){return Array.isArray(e)?e:[e]}!function(e){e.OfficeDocument="http://schemas.openxmlformats.or` &&
             `g/officeDocument/2006/relationships/officeDocument",e.FontTable="http://schemas.openxmlformats.org/officeDocument/2006/relationships/fontTable",e.Image="http://schemas.openxmlformats.org/officeDocumen` &&
             `t/2006/relationships/image",e.Numbering="http://schemas.openxmlformats.org/officeDocument/2006/relationships/numbering",e.Styles="http://schemas.openxmlformats.org/officeDocument/2006/relationships/st` &&
             `yles",e.StylesWithEffects="http://schemas.microsoft.com/office/2007/relationships/stylesWithEffects",e.Theme="http://schemas.openxmlformats.org/officeDocument/2006/relationships/theme",e.Settings="htt` &&
             `p://schemas.openxmlformats.org/officeDocument/2006/relationships/settings",e.WebSettings="http://schemas.openxmlformats.org/officeDocument/2006/relationships/webSettings",e.Hyperlink="http://schemas.o` &&
             `penxmlformats.org/officeDocument/2006/relationships/hyperlink",e.Footnotes="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footnotes",e.Endnotes="http://schemas.openxmlformats.org` &&
             `/officeDocument/2006/relationships/endnotes",e.Footer="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer",e.Header="http://schemas.openxmlformats.org/officeDocument/2006/relat` &&
             `ionships/header",e.ExtendedProperties="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties",e.CoreProperties="http://schemas.openxmlformats.org/package/2006/relatio` &&
             `nships/metadata/core-properties",e.CustomProperties="http://schemas.openxmlformats.org/package/2006/relationships/metadata/custom-properties",e.Comments="http://schemas.openxmlformats.org/officeDocume` &&
             `nt/2006/relationships/comments",e.CommentsExtended="http://schemas.microsoft.com/office/2011/relationships/commentsExtended",e.AltChunk="http://schemas.openxmlformats.org/officeDocument/2006/relations` &&
             `hips/aFChunk"}(r||(r={}));const m="http://schemas.openxmlformats.org/wordprocessingml/2006/main",u={mul:.05,unit:"pt"},p={mul:1/12700,unit:"pt"},d={mul:.5,unit:"pt"},g={mul:.125,unit:"pt",min:.25,max:` &&
             `12},f={mul:1,unit:"pt"},b={mul:.02,unit:"%"};function y(e,t=u){if(null==e||/.+(p[xt]|[%])$/.test(e))return e;var r=parseInt(e)*t.mul;return t.min&&t.max&&(r=function(e,t,r){return t>e?t:r<e?r:e}(r,t.m` &&
             `in,t.max)),``${r.toFixed(2)}${t.unit}``}function k(e,t,r){if(e.namespaceURI!=m)return!1;switch(e.localName){case"color":t.color=r.attr(e,"val");break;case"sz":t.fontSize=r.lengthAttr(e,"val",d);break;` &&
             `default:return!1}return!0}class v{elements(e,t=null){const r=[];for(let a=0,s=e.childNodes.length;a<s;a++){let s=e.childNodes.item(a);s.nodeType!=Node.ELEMENT_NODE||null!=t&&s.localName!=t||r.push(s)}` &&
             `return r}element(e,t){for(let r=0,a=e.childNodes.length;r<a;r++){let a=e.childNodes.item(r);if(1==a.nodeType&&a.localName==t)return a}return null}elementAttr(e,t,r){var a=this.element(e,t);return a?th` &&
             `is.attr(a,r):void 0}attrs(e){return Array.from(e.attributes)}attr(e,t){for(let r=0,a=e.attributes.length;r<a;r++){let a=e.attributes.item(r);if(a.localName==t)return a.value}return null}intAttr(e,t,r=` &&
             `null){var a=this.attr(e,t);return a?parseInt(a):r}hexAttr(e,t,r=null){var a=this.attr(e,t);return a?parseInt(a,16):r}floatAttr(e,t,r=null){var a=this.attr(e,t);return a?parseFloat(a):r}boolAttr(e,t,r=` &&
             `null){return function(e,t=!1){switch(e){case"1":case"on":case"true":return!0;case"0":case"off":case"false":return!1;default:return t}}(this.attr(e,t),r)}lengthAttr(e,t,r=u){return y(this.attr(e,t),r)}` &&
             `}const w=new v;class P{constructor(e,t){this._package=e,this.path=t}async load(){this.rels=await this._package.loadRelationships(this.path);const e=await this._package.load(this.path),t=this._package.` &&
             `parseXmlDocument(e);this._package.options.keepOrigin&&(this._xmlDocument=t),this.parseXml(t.firstElementChild)}save(){var e;this._package.update(this.path,(e=this._xmlDocument,(new XMLSerializer).seri` &&
             `alizeToString(e)))}parseXml(e){}}const S={embedRegular:"regular",embedBold:"bold",embedItalic:"italic",embedBoldItalic:"boldItalic"};function M(e,t){return t.elements(e).map(e=>function(e,t){let r={na` &&
             `me:t.attr(e,"name"),embedFontRefs:[]};for(let a of t.elements(e))switch(a.localName){case"family":r.family=t.attr(a,"val");break;case"altName":r.altName=t.attr(a,"val");break;case"embedRegular":case"e` &&
             `mbedBold":case"embedItalic":case"embedBoldItalic":r.embedFontRefs.push(x(a,t))}return r}(e,t))}function x(e,t){return{id:t.attr(e,"id"),key:t.attr(e,"fontKey"),type:S[e.localName]}}class N extends P{p` &&
             `arseXml(e){this.fonts=M(e,this._package.xmlParser)}}class C{constructor(e,t){this._zip=e,this.options=t,this.xmlParser=new v}get(e){const t=function(e){return e.startsWith("/")?e.substr(1):e}(e);retur` &&
             `n this._zip.files[t]??this._zip.files[t.replace(/\//g,"\\")]}update(e,t){this._zip.file(e,t)}static async load(e,r){const a=await t.loadAsync(e);return new C(a,r)}save(e="blob"){return this._zip.gener` &&
             `ateAsync({type:e})}load(e,t="string"){return this.get(e)?.async(t)??Promise.resolve(null)}async loadRelationships(e=null){let t="_rels/.rels";if(null!=e){const[r,a]=s(e);t=``${r}_rels/${a}.rels``}cons` &&
             `t r=await this.load(t);return r?(a=this.parseXmlDocument(r).firstElementChild,(n=this.xmlParser).elements(a).map(e=>({id:n.attr(e,"Id"),type:n.attr(e,"Type"),target:n.attr(e,"Target"),targetMode:n.att` &&
             `r(e,"TargetMode")}))):null;var a,n}async loadContentTypes(){const e=await this.load("[Content_Types].xml");return e?(t=this.parseXmlDocument(e).firstElementChild,(r=this.xmlParser).elements(t).map(e=>` &&
             `({extension:r.attr(e,"Extension"),partName:r.attr(e,"PartName"),contentType:r.attr(e,"ContentType")}))):[];var t,r}parseXmlDocument(e){return function(e,t=!1){var r;t&&(e=e.replace(/<[?].*[?]>/,"")),e` &&
             `=65279===(r=e).charCodeAt(0)?r.substring(1):r;const a=(new DOMParser).parseFromString(e,"application/xml"),s=(n=a,n.getElementsByTagName("parsererror")[0]?.textContent);var n;if(s)throw new Error(s);r` &&
             `eturn a}(e,this.options.trimXmlDeclaration)}}class A extends P{constructor(e,t,r){super(e,t),this._documentParser=r}parseXml(e){this.body=this._documentParser.parseDocumentFile(e)}}function T(e,t){ret` &&
             `urn{type:t.attr(e,"val"),color:t.attr(e,"color"),size:t.lengthAttr(e,"sz",g),offset:t.lengthAttr(e,"space",f),frame:t.boolAttr(e,"frame"),shadow:t.boolAttr(e,"shadow")}}function E(e,t){var r={};for(le` &&
             `t a of t.elements(e))switch(a.localName){case"left":r.left=T(a,t);break;case"top":r.top=T(a,t);break;case"right":r.right=T(a,t);break;case"bottom":r.bottom=T(a,t)}return r}var R,B;function D(e,t=w){va` &&
             `r r={};for(let a of t.elements(e))switch(a.localName){case"pgSz":r.pageSize={width:t.lengthAttr(a,"w"),height:t.lengthAttr(a,"h"),orientation:t.attr(a,"orient")};break;case"type":r.type=t.attr(a,"val"` &&
             `);break;case"pgMar":r.pageMargins={left:t.lengthAttr(a,"left"),right:t.lengthAttr(a,"right"),top:t.lengthAttr(a,"top"),bottom:t.lengthAttr(a,"bottom"),header:t.lengthAttr(a,"header"),footer:t.lengthAt` &&
             `tr(a,"footer"),gutter:t.lengthAttr(a,"gutter")};break;case"cols":r.columns=L(a,t);break;case"headerReference":(r.headerRefs??(r.headerRefs=[])).push(F(a,t));break;case"footerReference":(r.footerRefs??` &&
             `(r.footerRefs=[])).push(F(a,t));break;case"titlePg":r.titlePage=t.boolAttr(a,"val",!0);break;case"pgBorders":r.pageBorders=E(a,t);break;case"pgNumType":r.pageNumber=$(a,t)}return r}function L(e,t){ret` &&
             `urn{numberOfColumns:t.intAttr(e,"num"),space:t.lengthAttr(e,"space"),separator:t.boolAttr(e,"sep"),equalWidth:t.boolAttr(e,"equalWidth",!0),columns:t.elements(e,"col").map(e=>({width:t.lengthAttr(e,"w` &&
             `"),space:t.lengthAttr(e,"space")}))}}function $(e,t){return{chapSep:t.attr(e,"chapSep"),chapStyle:t.attr(e,"chapStyle"),format:t.attr(e,"fmt"),start:t.intAttr(e,"start")}}function F(e,t){return{id:t.a` &&
             `ttr(e,"id"),type:t.attr(e,"type")}}function H(e,t){let r={};for(let a of t.elements(e))I(a,r,t);return r}function I(e,t,r){return!!k(e,t,r)}function O(e,t){let r={};for(let a of t.elements(e))_(a,r,t)` &&
             `;return r}function _(e,t,r){if(e.namespaceURI!=m)return!1;if(k(e,t,r))return!0;switch(e.localName){case"tabs":t.tabs=function(e,t){return t.elements(e,"tab").map(e=>({position:t.lengthAttr(e,"pos"),le` &&
             `ader:t.attr(e,"leader"),style:t.attr(e,"val")}))}(e,r);break;case"sectPr":t.sectionProps=D(e,r);break;case"numPr":t.numbering=function(e,t){var r={};for(let a of t.elements(e))switch(a.localName){case` &&
             `"numId":r.id=t.attr(a,"val");break;case"ilvl":r.level=t.intAttr(a,"val")}return r}(e,r);break;case"spacing":return t.lineSpacing=function(e,t){return{before:t.lengthAttr(e,"before"),after:t.lengthAttr` &&
             `(e,"after"),line:t.intAttr(e,"line"),lineRule:t.attr(e,"lineRule")}}(e,r),!1;case"textAlignment":return t.textAlignment=r.attr(e,"val"),!1;case"keepLines":t.keepLines=r.boolAttr(e,"val",!0);break;case` &&
             `"keepNext":t.keepNext=r.boolAttr(e,"val",!0);break;case"pageBreakBefore":t.pageBreakBefore=r.boolAttr(e,"val",!0);break;case"outlineLvl":t.outlineLevel=r.intAttr(e,"val");break;case"pStyle":t.styleNam` &&
             `e=r.attr(e,"val");break;case"rPr":t.runProps=H(e,r);break;default:return!1}return!0}function j(e,t){let r={id:t.attr(e,"numId"),overrides:[]};for(let a of t.elements(e))switch(a.localName){case"abstra` &&
             `ctNumId":r.abstractId=t.attr(a,"val");break;case"lvlOverride":r.overrides.push(W(a,t))}return r}function z(e,t){let r={id:t.attr(e,"abstractNumId"),levels:[]};for(let a of t.elements(e))switch(a.local` &&
             `Name){case"name":r.name=t.attr(a,"val");break;case"multiLevelType":r.multiLevelType=t.attr(a,"val");break;case"numStyleLink":r.numberingStyleLink=t.attr(a,"val");break;case"styleLink":r.styleLink=t.at` &&
             `tr(a,"val");break;case"lvl":r.levels.push(V(a,t))}return r}function V(e,t){let r={level:t.intAttr(e,"ilvl")};for(let a of t.elements(e))switch(a.localName){case"start":r.start=t.attr(a,"val");break;ca` &&
             `se"lvlRestart":r.restart=t.intAttr(a,"val");break;case"numFmt":r.format=t.attr(a,"val");break;case"lvlText":r.text=t.attr(a,"val");break;case"lvlJc":r.justification=t.attr(a,"val");break;case"lvlPicBu` &&
             `lletId":r.bulletPictureId=t.attr(a,"val");break;case"pStyle":r.paragraphStyle=t.attr(a,"val");break;case"pPr":r.paragraphProps=O(a,t);break;case"rPr":r.runProps=H(a,t)}return r}function W(e,t){let r={` &&
             `level:t.intAttr(e,"ilvl")};for(let a of t.elements(e))switch(a.localName){case"startOverride":r.start=t.intAttr(a,"val");break;case"lvl":r.numberingLevel=V(a,t)}return r}function X(e,t){var r=t.elemen` &&
             `t(e,"pict"),a=r&&t.element(r,"shape"),s=a&&t.element(a,"imagedata");return s?{id:t.attr(e,"numPicBulletId"),referenceId:t.attr(s,"id"),style:t.attr(a,"style")}:null}!function(e){e.Continuous="continuo` &&
             `us",e.NextPage="nextPage",e.NextColumn="nextColumn",e.EvenPage="evenPage",e.OddPage="oddPage"}(R||(R={}));class G extends P{constructor(e,t,r){super(e,t),this._documentParser=r}parseXml(e){Object.assi` &&
             `gn(this,function(e,t){let r={numberings:[],abstractNumberings:[],bulletPictures:[]};for(let a of t.elements(e))switch(a.localName){case"num":r.numberings.push(j(a,t));break;case"abstractNum":r.abstrac` &&
             `tNumberings.push(z(a,t));break;case"numPicBullet":r.bulletPictures.push(X(a,t))}return r}(e,this._package.xmlParser)),this.domNumberings=this._documentParser.parseNumberingFile(e)}}class U extends P{c` &&
             `onstructor(e,t,r){super(e,t),this._documentParser=r}parseXml(e){this.styles=this._documentParser.parseStylesFile(e)}}!function(e){e.Document="document",e.Paragraph="paragraph",e.Run="run",e.Break="bre` &&
             `ak",e.NoBreakHyphen="noBreakHyphen",e.Table="table",e.Row="row",e.Cell="cell",e.Hyperlink="hyperlink",e.SmartTag="smartTag",e.Drawing="drawing",e.Image="image",e.Text="text",e.Tab="tab",e.Symbol="symb` &&
             `ol",e.BookmarkStart="bookmarkStart",e.BookmarkEnd="bookmarkEnd",e.Footer="footer",e.Header="header",e.FootnoteReference="footnoteReference",e.EndnoteReference="endnoteReference",e.Footnote="footnote",` &&
             `e.Endnote="endnote",e.SimpleField="simpleField",e.ComplexField="complexField",e.Instruction="instruction",e.VmlPicture="vmlPicture",e.MmlMath="mmlMath",e.MmlMathParagraph="mmlMathParagraph",e.MmlFract` &&
             `ion="mmlFraction",e.MmlFunction="mmlFunction",e.MmlFunctionName="mmlFunctionName",e.MmlNumerator="mmlNumerator",e.MmlDenominator="mmlDenominator",e.MmlRadical="mmlRadical",e.MmlBase="mmlBase",e.MmlDeg` &&
             `ree="mmlDegree",e.MmlSuperscript="mmlSuperscript",e.MmlSubscript="mmlSubscript",e.MmlPreSubSuper="mmlPreSubSuper",e.MmlSubArgument="mmlSubArgument",e.MmlSuperArgument="mmlSuperArgument",e.MmlNary="mml`.
    result = result &&
             `Nary",e.MmlDelimiter="mmlDelimiter",e.MmlRun="mmlRun",e.MmlEquationArray="mmlEquationArray",e.MmlLimit="mmlLimit",e.MmlLimitLower="mmlLimitLower",e.MmlMatrix="mmlMatrix",e.MmlMatrixRow="mmlMatrixRow",` &&
             `e.MmlBox="mmlBox",e.MmlBar="mmlBar",e.MmlGroupChar="mmlGroupChar",e.VmlElement="vmlElement",e.Inserted="inserted",e.Deleted="deleted",e.DeletedText="deletedText",e.Comment="comment",e.CommentReference` &&
             `="commentReference",e.CommentRangeStart="commentRangeStart",e.CommentRangeEnd="commentRangeEnd",e.AltChunk="altChunk"}(B||(B={}));class q{constructor(){this.children=[],this.cssStyle={}}}class J exten` &&
             `ds q{constructor(){super(...arguments),this.type=B.Header}}class Z extends q{constructor(){super(...arguments),this.type=B.Footer}}class Y extends P{constructor(e,t,r){super(e,t),this._documentParser=` &&
             `r}parseXml(e){this.rootElement=this.createRootElement(),this.rootElement.children=this._documentParser.parseBodyElements(e)}}class K extends Y{createRootElement(){return new J}}class Q extends Y{creat` &&
             `eRootElement(){return new Z}}function ee(e){if(void 0!==e)return parseInt(e)}class te extends P{parseXml(e){this.props=function(e,t){const r={};for(let a of t.elements(e))switch(a.localName){case"Temp` &&
             `late":r.template=a.textContent;break;case"Pages":r.pages=ee(a.textContent);break;case"Words":r.words=ee(a.textContent);break;case"Characters":r.characters=ee(a.textContent);break;case"Application":r.a` &&
             `pplication=a.textContent;break;case"Lines":r.lines=ee(a.textContent);break;case"Paragraphs":r.paragraphs=ee(a.textContent);break;case"Company":r.company=a.textContent;break;case"AppVersion":r.appVersi` &&
             `on=a.textContent}return r}(e,this._package.xmlParser)}}class re extends P{parseXml(e){this.props=function(e,t){const r={};for(let a of t.elements(e))switch(a.localName){case"title":r.title=a.textConte` &&
             `nt;break;case"description":r.description=a.textContent;break;case"subject":r.subject=a.textContent;break;case"creator":r.creator=a.textContent;break;case"keywords":r.keywords=a.textContent;break;case"` &&
             `language":r.language=a.textContent;break;case"lastModifiedBy":r.lastModifiedBy=a.textContent;break;case"revision":a.textContent&&(r.revision=parseInt(a.textContent))}return r}(e,this._package.xmlParse` &&
             `r)}}class ae{}function se(e,t){var r={name:t.attr(e,"name"),colors:{}};for(let n of t.elements(e)){var a=t.element(n,"srgbClr"),s=t.element(n,"sysClr");a?r.colors[n.localName]=t.attr(a,"val"):s&&(r.co` &&
             `lors[n.localName]=t.attr(s,"lastClr"))}return r}function ne(e,t){var r={name:t.attr(e,"name")};for(let a of t.elements(e))switch(a.localName){case"majorFont":r.majorFont=le(a,t);break;case"minorFont":` &&
             `r.minorFont=le(a,t)}return r}function le(e,t){return{latinTypeface:t.elementAttr(e,"latin","typeface"),eaTypeface:t.elementAttr(e,"ea","typeface"),csTypeface:t.elementAttr(e,"cs","typeface")}}class oe` &&
             ` extends P{constructor(e,t){super(e,t)}parseXml(e){this.theme=function(e,t){var r=new ae,a=t.element(e,"themeElements");for(let e of t.elements(a))switch(e.localName){case"clrScheme":r.colorScheme=se(` &&
             `e,t);break;case"fontScheme":r.fontScheme=ne(e,t)}return r}(e,this._package.xmlParser)}}class ie{}class ce extends ie{constructor(){super(...arguments),this.type=B.Footnote}}class he extends ie{constru` &&
             `ctor(){super(...arguments),this.type=B.Endnote}}class me extends P{constructor(e,t,r){super(e,t),this._documentParser=r}}class ue extends me{constructor(e,t,r){super(e,t,r)}parseXml(e){this.notes=this` &&
             `._documentParser.parseNotes(e,"footnote",ce)}}class pe extends me{constructor(e,t,r){super(e,t,r)}parseXml(e){this.notes=this._documentParser.parseNotes(e,"endnote",he)}}function de(e,t){var r={defaul` &&
             `tNoteIds:[]};for(let a of t.elements(e))switch(a.localName){case"numFmt":r.nummeringFormat=t.attr(a,"val");break;case"footnote":case"endnote":r.defaultNoteIds.push(t.attr(a,"id"))}return r}class ge ex` &&
             `tends P{constructor(e,t){super(e,t)}parseXml(e){this.settings=function(e,t){var r={};for(let a of t.elements(e))switch(a.localName){case"defaultTabStop":r.defaultTabStop=t.lengthAttr(a,"val");break;ca` &&
             `se"footnotePr":r.footnoteProps=de(a,t);break;case"endnotePr":r.endnoteProps=de(a,t);break;case"autoHyphenation":r.autoHyphenation=t.boolAttr(a,"val");break;case"evenAndOddHeaders":r.evenAndOddHeaders=` &&
             `t.boolAttr(a,"val",!0)}return r}(e,this._package.xmlParser)}}class fe extends P{parseXml(e){this.props=function(e,t){return t.elements(e,"property").map(e=>{const r=e.firstChild;return{formatId:t.attr` &&
             `(e,"fmtid"),name:t.attr(e,"name"),type:r.nodeName,value:r.textContent}})}(e,this._package.xmlParser)}}class be extends P{constructor(e,t,r){super(e,t),this._documentParser=r}parseXml(e){this.comments=` &&
             `this._documentParser.parseComments(e),this.commentMap=l(this.comments,e=>e.id)}}class ye extends P{constructor(e,t){super(e,t),this.comments=[]}parseXml(e){const t=this._package.xmlParser;for(let r of` &&
             ` t.elements(e,"commentEx"))this.comments.push({paraId:t.attr(r,"paraId"),paraIdParent:t.attr(r,"paraIdParent"),done:t.boolAttr(r,"done")});this.commentMap=l(this.comments,e=>e.paraId)}}const ke=[{type` &&
             `:r.OfficeDocument,target:"word/document.xml"},{type:r.ExtendedProperties,target:"docProps/app.xml"},{type:r.CoreProperties,target:"docProps/core.xml"},{type:r.CustomProperties,target:"docProps/custom.` &&
             `xml"}];class ve{constructor(){this.parts=[],this.partsMap={},this.contentTypes=[]}static async load(e,t,r){var a=new ve;return a._options=r,a._parser=t,a._package=await C.load(e,r),a.rels=await a._pac` &&
             `kage.loadRelationships(),a.contentTypes=await a._package.loadContentTypes(),await Promise.all(ke.map(e=>{const t=a.rels.find(t=>t.type===e.type)??e;return a.loadRelationshipPart(t.target,t.type)})),a}` &&
             `save(e="blob"){return this._package.save(e)}async loadRelationshipPart(e,t){if(this.partsMap[e])return this.partsMap[e];if(!this._package.get(e))return null;let a=null;switch(t){case r.OfficeDocument:` &&
             `this.documentPart=a=new A(this._package,e,this._parser);break;case r.FontTable:this.fontTablePart=a=new N(this._package,e);break;case r.Numbering:this.numberingPart=a=new G(this._package,e,this._parse` &&
             `r);break;case r.Styles:this.stylesPart=a=new U(this._package,e,this._parser);break;case r.Theme:this.themePart=a=new oe(this._package,e);break;case r.Footnotes:this.footnotesPart=a=new ue(this._packag` &&
             `e,e,this._parser);break;case r.Endnotes:this.endnotesPart=a=new pe(this._package,e,this._parser);break;case r.Footer:a=new Q(this._package,e,this._parser);break;case r.Header:a=new K(this._package,e,t` &&
             `his._parser);break;case r.CoreProperties:this.corePropsPart=a=new re(this._package,e);break;case r.ExtendedProperties:this.extendedPropsPart=a=new te(this._package,e);break;case r.CustomProperties:a=n` &&
             `ew fe(this._package,e);break;case r.Settings:this.settingsPart=a=new ge(this._package,e);break;case r.Comments:this.commentsPart=a=new be(this._package,e,this._parser);break;case r.CommentsExtended:th` &&
             `is.commentsExtendedPart=a=new ye(this._package,e)}if(null==a)return Promise.resolve(null);if(this.partsMap[e]=a,this.parts.push(a),await a.load(),a.rels?.length>0){const[e]=s(a.path);await Promise.all` &&
             `(a.rels.map(t=>this.loadRelationshipPart(n(t.target,e),t.type)))}return a}async loadDocumentImage(e,t){const r=this.getPathById(t??this.documentPart,e);return r?this.blobToURL(await this._package.load` &&
             `(r,"blob"),r):null}async loadNumberingImage(e){const t=this.getPathById(this.numberingPart,e);return t?this.blobToURL(await this._package.load(t,"blob"),t):null}async loadFont(e,t){const r=this.getPat` &&
             `hById(this.fontTablePart,e);if(!r)return null;const a=await this._package.load(r,"uint8array");return a?this.blobToURL(new Blob([we(a,t)]),r):a}async loadAltChunk(e,t){const r=this.getPathById(t??this` &&
             `.documentPart,e);return r?this._package.load(r,"string"):Promise.resolve(null)}blobToURL(e,t){if(!e)return null;if(t){const r=this.contentTypes.find(e=>e.partName===t||e.extension&&t.endsWith(``.${e.e` &&
             `xtension}``));e=r?new Blob([e],{type:r.contentType}):e}return this._options.useBase64URL?function(e){return new Promise((t,r)=>{const a=new FileReader;a.onloadend=()=>t(a.result),a.onerror=()=>r(),a.r` &&
             `eadAsDataURL(e)})}(e):URL.createObjectURL(e)}findPartByRelId(e,t=null){var r=(t.rels??this.rels).find(t=>t.id==e);const a=t?s(t.path)[0]:"";return r?this.partsMap[n(r.target,a)]:null}getPathById(e,t){` &&
             `const r=e.rels.find(e=>e.id==t),[a]=s(e.path);return r?n(r.target,a):null}}function we(e,t){const r=t.replace(/{|}|-/g,""),a=new Array(16);for(let e=0;e<16;e++)a[16-e-1]=parseInt(r.substring(2*e,2*e+2` &&
             `),16);for(let t=0;t<32;t++)e[t]=e[t]^a[t%16];return e}function Pe(e,t){return{type:B.BookmarkStart,id:t.attr(e,"id"),name:t.attr(e,"name"),colFirst:t.intAttr(e,"colFirst"),colLast:t.intAttr(e,"colLast` &&
             `")}}function Se(e,t){return{type:B.BookmarkEnd,id:t.attr(e,"id")}}class Me extends q{constructor(){super(...arguments),this.type=B.VmlElement,this.attrs={}}}function xe(e,t){var r=new Me;switch(e.loca` &&
             `lName){case"rect":r.tagName="rect",Object.assign(r.attrs,{width:"100%",height:"100%"});break;case"oval":r.tagName="ellipse",Object.assign(r.attrs,{cx:"50%",cy:"50%",rx:"50%",ry:"50%"});break;case"line` &&
             `":r.tagName="line";break;case"shape":r.tagName="g";break;case"textbox":r.tagName="foreignObject",Object.assign(r.attrs,{width:"100%",height:"100%"});break;default:return null}for(const t of w.attrs(e)` &&
             `)switch(t.localName){case"style":r.cssStyleText=t.value;break;case"fillcolor":r.attrs.fill=t.value;break;case"from":const[e,a]=Ae(t.value);Object.assign(r.attrs,{x1:e,y1:a});break;case"to":const[s,n]=` &&
             `Ae(t.value);Object.assign(r.attrs,{x2:s,y2:n})}for(const a of w.elements(e))switch(a.localName){case"stroke":Object.assign(r.attrs,Ne(a));break;case"fill":Object.assign(r.attrs,Ce());break;case"imaged` &&
             `ata":r.tagName="image",Object.assign(r.attrs,{width:"100%",height:"100%"}),r.imageHref={id:w.attr(a,"id"),title:w.attr(a,"title")};break;case"txbxContent":r.children.push(...t.parseBodyElements(a));br` &&
             `eak;default:const e=xe(a,t);e&&r.children.push(e)}return r}function Ne(e){return{stroke:w.attr(e,"color"),"stroke-width":w.lengthAttr(e,"weight",p)??"1px"}}function Ce(e){return{}}function Ae(e){retur` &&
             `n e.split(",")}class Te extends q{constructor(){super(...arguments),this.type=B.Comment}}class Ee extends q{constructor(e){super(),this.id=e,this.type=B.CommentReference}}class Re extends q{constructo` &&
             `r(e){super(),this.id=e,this.type=B.CommentRangeStart}}class Be extends q{constructor(e){super(),this.id=e,this.type=B.CommentRangeEnd}}var De="inherit",Le="black",$e="black",Fe="transparent";const He=` &&
             `[],Ie={oMath:B.MmlMath,oMathPara:B.MmlMathParagraph,f:B.MmlFraction,func:B.MmlFunction,fName:B.MmlFunctionName,num:B.MmlNumerator,den:B.MmlDenominator,rad:B.MmlRadical,deg:B.MmlDegree,e:B.MmlBase,sSup` &&
             `:B.MmlSuperscript,sSub:B.MmlSubscript,sPre:B.MmlPreSubSuper,sup:B.MmlSuperArgument,sub:B.MmlSubArgument,d:B.MmlDelimiter,nary:B.MmlNary,eqArr:B.MmlEquationArray,lim:B.MmlLimit,limLow:B.MmlLimitLower,m` &&
             `:B.MmlMatrix,mr:B.MmlMatrixRow,box:B.MmlBox,bar:B.MmlBar,groupChr:B.MmlGroupChar};class Oe{constructor(e){this.options={ignoreWidth:!1,debug:!1,...e}}parseNotes(e,t,r){var a=[];for(let s of w.elements` &&
             `(e,t)){const e=new r;e.id=w.attr(s,"id"),e.noteType=w.attr(s,"type"),e.children=this.parseBodyElements(s),a.push(e)}return a}parseComments(e){var t=[];for(let r of w.elements(e,"comment")){const e=new` &&
             ` Te;e.id=w.attr(r,"id"),e.author=w.attr(r,"author"),e.initials=w.attr(r,"initials"),e.date=w.attr(r,"date"),e.children=this.parseBodyElements(r),t.push(e)}return t}parseDocumentFile(e){var t=w.element` &&
             `(e,"body"),r=w.element(e,"background"),a=w.element(t,"sectPr");return{type:B.Document,children:this.parseBodyElements(t),props:a?D(a,w):{},cssStyle:r?this.parseBackground(r):{}}}parseBackground(e){var` &&
             ` t={},r=je.colorAttr(e,"color");return r&&(t["background-color"]=r),t}parseBodyElements(e){var t=[];for(const r of w.elements(e))switch(r.localName){case"p":t.push(this.parseParagraph(r));break;case"a` &&
             `ltChunk":t.push(this.parseAltChunk(r));break;case"tbl":t.push(this.parseTable(r));break;case"sdt":t.push(...this.parseSdt(r,e=>this.parseBodyElements(e)))}return t}parseStylesFile(e){var t=[];for(cons` &&
             `t r of w.elements(e))switch(r.localName){case"style":t.push(this.parseStyle(r));break;case"docDefaults":t.push(this.parseDefaultStyles(r))}return t}parseDefaultStyles(e){var t={id:null,name:null,targe` &&
             `t:null,basedOn:null,styles:[]};for(const s of w.elements(e))switch(s.localName){case"rPrDefault":var r=w.element(s,"rPr");r&&t.styles.push({target:"span",values:this.parseDefaultProperties(r,{})});bre` &&
             `ak;case"pPrDefault":var a=w.element(s,"pPr");a&&t.styles.push({target:"p",values:this.parseDefaultProperties(a,{})})}return t}parseStyle(e){var t={id:w.attr(e,"styleId"),isDefault:w.boolAttr(e,"defaul` &&
             `t"),name:null,target:null,basedOn:null,styles:[],linked:null};switch(w.attr(e,"type")){case"paragraph":t.target="p";break;case"table":t.target="table";break;case"character":t.target="span"}for(const r` &&
             ` of w.elements(e))switch(r.localName){case"basedOn":t.basedOn=w.attr(r,"val");break;case"name":t.name=w.attr(r,"val");break;case"link":t.linked=w.attr(r,"val");break;case"next":t.next=w.attr(r,"val");` &&
             `break;case"aliases":t.aliases=w.attr(r,"val").split(",");break;case"pPr":t.styles.push({target:"p",values:this.parseDefaultProperties(r,{})}),t.paragraphProps=O(r,w);break;case"rPr":t.styles.push({tar` &&
             `get:"span",values:this.parseDefaultProperties(r,{})}),t.runProps=H(r,w);break;case"tblPr":case"tcPr":t.styles.push({target:"td",values:this.parseDefaultProperties(r,{})});break;case"tblStylePr":for(le` &&
             `t e of this.parseTableStyle(r))t.styles.push(e);break;case"rsid":case"qFormat":case"hidden":case"semiHidden":case"unhideWhenUsed":case"autoRedefine":case"uiPriority":break;default:this.options.debug&&` &&
             `console.warn(``DOCX: Unknown style element: ${r.localName}``)}return t}parseTableStyle(e){var t=[],r="",a="";switch(w.attr(e,"type")){case"firstRow":a=".first-row",r="tr.first-row td";break;case"lastR` &&
             `ow":a=".last-row",r="tr.last-row td";break;case"firstCol":a=".first-col",r="td.first-col";break;case"lastCol":a=".last-col",r="td.last-col";break;case"band1Vert":a=":not(.no-vband)",r="td.odd-col";bre` &&
             `ak;case"band2Vert":a=":not(.no-vband)",r="td.even-col";break;case"band1Horz":a=":not(.no-hband)",r="tr.odd-row";break;case"band2Horz":a=":not(.no-hband)",r="tr.even-row";break;default:return[]}for(con` &&
             `st s of w.elements(e))switch(s.localName){case"pPr":t.push({target:``${r} p``,mod:a,values:this.parseDefaultProperties(s,{})});break;case"rPr":t.push({target:``${r} span``,mod:a,values:this.parseDefau` &&
             `ltProperties(s,{})});break;case"tblPr":case"tcPr":t.push({target:r,mod:a,values:this.parseDefaultProperties(s,{})})}return t}parseNumberingFile(e){const t=[],r=[],a=[];for(const s of w.elements(e))swi` &&
             `tch(s.localName){case"abstractNum":t.push(...this.parseAbstractNumbering(s,a));break;case"numPicBullet":a.push(this.parseNumberingPicBullet(s));break;case"num":r.push({numId:w.attr(s,"numId"),abstract` &&
             `NumId:w.elementAttr(s,"abstractNumId","val")})}return r.flatMap(e=>t.filter(t=>e.abstractNumId==t.id).map(t=>({...t,id:e.numId})))}parseNumberingPicBullet(e){var t=w.element(e,"pict"),r=t&&w.element(t` &&
             `,"shape"),a=r&&w.element(r,"imagedata");return a?{id:w.intAttr(e,"numPicBulletId"),src:w.attr(a,"id"),style:w.attr(r,"style")}:null}parseAbstractNumbering(e,t){var r=[],a=w.attr(e,"abstractNumId");for` &&
             `(const s of w.elements(e))if("lvl"===s.localName)r.push(this.parseNumberingLevel(a,s,t));return r}parseNumberingLevel(e,t,r){var a={id:e,level:w.intAttr(t,"ilvl"),start:1,pStyleName:void 0,pStyle:{},r` &&
             `Style:{},suff:"tab"};for(const e of w.elements(t))switch(e.localName){case"start":a.start=w.intAttr(e,"val");break;case"pPr":this.parseDefaultProperties(e,a.pStyle);break;case"rPr":this.parseDefaultPr` &&
             `operties(e,a.rStyle);break;case"lvlPicBulletId":var s=w.intAttr(e,"val");a.bullet=r.find(e=>e?.id==s);break;case"lvlText":a.levelText=w.attr(e,"val");break;case"pStyle":a.pStyleName=w.attr(e,"val");br`.
    result = result &&
             `eak;case"numFmt":a.format=w.attr(e,"val");break;case"suff":a.suff=w.attr(e,"val")}return a}parseSdt(e,t){const r=w.element(e,"sdtContent");return r?t(r):[]}parseChange(e,t,r){return{type:e,children:r(` &&
             `t)?.children??[],id:w.attr(t,"id"),author:w.attr(t,"author"),date:w.attr(t,"date")}}parseAltChunk(e){return{type:B.AltChunk,children:[],id:w.attr(e,"id")}}parseParagraph(e){var t={type:B.Paragraph,chi` &&
             `ldren:[]};for(let r of w.elements(e))switch(r.localName){case"pPr":this.parseParagraphProperties(r,t);break;case"r":t.children.push(this.parseRun(r,t));break;case"hyperlink":t.children.push(this.parse` &&
             `Hyperlink(r,t));break;case"smartTag":t.children.push(this.parseSmartTag(r,t));break;case"bookmarkStart":t.children.push(Pe(r,w));break;case"bookmarkEnd":t.children.push(Se(r,w));break;case"commentRang` &&
             `eStart":t.children.push(new Re(w.attr(r,"id")));break;case"commentRangeEnd":t.children.push(new Be(w.attr(r,"id")));break;case"oMath":case"oMathPara":t.children.push(this.parseMathElement(r));break;ca` &&
             `se"sdt":t.children.push(...this.parseSdt(r,e=>this.parseParagraph(e).children));break;case"ins":t.children.push(this.parseChange(B.Inserted,r,e=>this.parseParagraph(e)));break;case"del":t.children.pus` &&
             `h(this.parseChange(B.Deleted,r,e=>this.parseParagraph(e)))}return t}parseParagraphProperties(e,t){this.parseDefaultProperties(e,t.cssStyle={},null,e=>{if(_(e,t,w))return!0;switch(e.localName){case"pSt` &&
             `yle":t.styleName=w.attr(e,"val");break;case"cnfStyle":t.className=ze.classNameOfCnfStyle(e);break;case"framePr":this.parseFrame(e,t);break;case"rPr":break;default:return!1}return!0})}parseFrame(e,t){"` &&
             `drop"==w.attr(e,"dropCap")&&(t.cssStyle.float="left")}parseHyperlink(e,t){var r={type:B.Hyperlink,parent:t,children:[]};r.anchor=w.attr(e,"anchor"),r.id=w.attr(e,"id");for(const t of w.elements(e))if(` &&
             `"r"===t.localName)r.children.push(this.parseRun(t,r));return r}parseSmartTag(e,t){var r={type:B.SmartTag,parent:t,children:[]},a=w.attr(e,"uri"),s=w.attr(e,"element");a&&(r.uri=a),s&&(r.element=s);for` &&
             `(const t of w.elements(e))switch(t.localName){case"r":r.children.push(this.parseRun(t,r));break;case"smartTag":r.children.push(this.parseSmartTag(t,r))}return r}parseRun(e,t){var r={type:B.Run,parent:` &&
             `t,children:[]};for(let t of w.elements(e))switch(t=this.checkAlternateContent(t),t?.localName){case"t":r.children.push({type:B.Text,text:t.textContent});break;case"delText":r.children.push({type:B.Del` &&
             `etedText,text:t.textContent});break;case"commentReference":r.children.push(new Ee(w.attr(t,"id")));break;case"fldSimple":r.children.push({type:B.SimpleField,instruction:w.attr(t,"instr"),lock:w.boolAt` &&
             `tr(t,"lock",!1),dirty:w.boolAttr(t,"dirty",!1)});break;case"instrText":r.fieldRun=!0,r.children.push({type:B.Instruction,text:t.textContent});break;case"fldChar":r.fieldRun=!0,r.children.push({type:B.` &&
             `ComplexField,charType:w.attr(t,"fldCharType"),lock:w.boolAttr(t,"lock",!1),dirty:w.boolAttr(t,"dirty",!1)});break;case"noBreakHyphen":r.children.push({type:B.NoBreakHyphen});break;case"br":r.children.` &&
             `push({type:B.Break,break:w.attr(t,"type")||"textWrapping"});break;case"lastRenderedPageBreak":r.children.push({type:B.Break,break:"lastRenderedPageBreak"});break;case"sym":r.children.push({type:B.Symb` &&
             `ol,font:a(w.attr(t,"font")),char:w.hexAttr(t,"char")});break;case"tab":r.children.push({type:B.Tab});break;case"footnoteReference":r.children.push({type:B.FootnoteReference,id:w.attr(t,"id")});break;c` &&
             `ase"endnoteReference":r.children.push({type:B.EndnoteReference,id:w.attr(t,"id")});break;case"drawing":let e=this.parseDrawing(t);e&&r.children.push(e);break;case"pict":r.children.push(this.parseVmlPi` &&
             `cture(t));break;case"rPr":this.parseRunProperties(t,r)}return r}parseMathElement(e){const t=``${e.localName}Pr``,r={type:Ie[e.localName],children:[]};for(const s of w.elements(e)){if(Ie[s.localName])r` &&
             `.children.push(this.parseMathElement(s));else if("r"==s.localName){var a=this.parseRun(s);a.type=B.MmlRun,r.children.push(a)}else s.localName==t&&(r.props=this.parseMathProperies(s))}return r}parseMat` &&
             `hProperies(e){const t={};for(const r of w.elements(e))switch(r.localName){case"chr":t.char=w.attr(r,"val");break;case"vertJc":t.verticalJustification=w.attr(r,"val");break;case"pos":t.position=w.attr(` &&
             `r,"val");break;case"degHide":t.hideDegree=w.boolAttr(r,"val");break;case"begChr":t.beginChar=w.attr(r,"val");break;case"endChr":t.endChar=w.attr(r,"val")}return t}parseRunProperties(e,t){this.parseDef` &&
             `aultProperties(e,t.cssStyle={},null,e=>{switch(e.localName){case"rStyle":t.styleName=w.attr(e,"val");break;case"vertAlign":t.verticalAlign=ze.valueOfVertAlign(e,!0);break;default:return!1}return!0})}p` &&
             `arseVmlPicture(e){const t={type:B.VmlPicture,children:[]};for(const r of w.elements(e)){const e=xe(r,this);e&&t.children.push(e)}return t}checkAlternateContent(e){if("AlternateContent"!=e.localName)re` &&
             `turn e;var t=w.element(e,"Choice");if(t){var r=w.attr(t,"Requires"),a=e.lookupNamespaceURI(r);if(He.includes(a))return t.firstElementChild}return w.element(e,"Fallback")?.firstElementChild}parseDrawin` &&
             `g(e){for(var t of w.elements(e))switch(t.localName){case"inline":case"anchor":return this.parseDrawingWrapper(t)}}parseDrawingWrapper(e){var t={type:B.Drawing,children:[],cssStyle:{}},r="anchor"==e.lo` &&
             `calName;let a=null,s=w.boolAttr(e,"simplePos");w.boolAttr(e,"behindDoc");let n={relative:"page",align:"left",offset:"0"},l={relative:"page",align:"top",offset:"0"};for(var o of w.elements(e))switch(o.` &&
             `localName){case"simplePos":s&&(n.offset=w.lengthAttr(o,"x",p),l.offset=w.lengthAttr(o,"y",p));break;case"extent":t.cssStyle.width=w.lengthAttr(o,"cx",p),t.cssStyle.height=w.lengthAttr(o,"cy",p);break;` &&
             `case"positionH":case"positionV":if(!s){let e="positionH"==o.localName?n:l;var i=w.element(o,"align"),c=w.element(o,"posOffset");e.relative=w.attr(o,"relativeFrom")??e.relative,i&&(e.align=i.textConten` &&
             `t),c&&(e.offset=y(c.textContent,p))}break;case"wrapTopAndBottom":a="wrapTopAndBottom";break;case"wrapNone":a="wrapNone";break;case"graphic":var h=this.parseGraphic(o);h&&t.children.push(h)}return"wrap` &&
             `TopAndBottom"==a?(t.cssStyle.display="block",n.align&&(t.cssStyle["text-align"]=n.align,t.cssStyle.width="100%")):"wrapNone"==a?(t.cssStyle.display="block",t.cssStyle.position="relative",t.cssStyle.wi` &&
             `dth="0px",t.cssStyle.height="0px",n.offset&&(t.cssStyle.left=n.offset),l.offset&&(t.cssStyle.top=l.offset)):!r||"left"!=n.align&&"right"!=n.align||(t.cssStyle.float=n.align),t}parseGraphic(e){var t=w.` &&
             `element(e,"graphicData");for(let e of w.elements(t))if("pic"===e.localName)return this.parsePicture(e);return null}parsePicture(e){var t={type:B.Image,src:"",cssStyle:{}},r=w.element(e,"blipFill"),a=w` &&
             `.element(r,"blip"),s=w.element(r,"srcRect");t.src=w.attr(a,"embed"),s&&(t.srcRect=[w.intAttr(s,"l",0)/1e5,w.intAttr(s,"t",0)/1e5,w.intAttr(s,"r",0)/1e5,w.intAttr(s,"b",0)/1e5]);var n=w.element(e,"spPr` &&
             `"),l=w.element(n,"xfrm");if(t.cssStyle.position="relative",l)for(var o of(t.rotation=w.intAttr(l,"rot",0)/6e4,w.elements(l)))switch(o.localName){case"ext":t.cssStyle.width=w.lengthAttr(o,"cx",p),t.css` &&
             `Style.height=w.lengthAttr(o,"cy",p);break;case"off":t.cssStyle.left=w.lengthAttr(o,"x",p),t.cssStyle.top=w.lengthAttr(o,"y",p)}return t}parseTable(e){var t={type:B.Table,children:[]};for(const r of w.` &&
             `elements(e))switch(r.localName){case"tr":t.children.push(this.parseTableRow(r));break;case"tblGrid":t.columns=this.parseTableColumns(r);break;case"tblPr":this.parseTableProperties(r,t)}return t}parseT` &&
             `ableColumns(e){var t=[];for(const r of w.elements(e))if("gridCol"===r.localName)t.push({width:w.lengthAttr(r,"w")});return t}parseTableProperties(e,t){switch(t.cssStyle={},t.cellStyle={},this.parseDef` &&
             `aultProperties(e,t.cssStyle,t.cellStyle,e=>{switch(e.localName){case"tblStyle":t.styleName=w.attr(e,"val");break;case"tblLook":t.className=ze.classNameOftblLook(e);break;case"tblpPr":this.parseTablePo` &&
             `sition(e,t);break;case"tblStyleColBandSize":t.colBandSize=w.intAttr(e,"val");break;case"tblStyleRowBandSize":t.rowBandSize=w.intAttr(e,"val");break;case"hidden":t.cssStyle.display="none";break;default` &&
             `:return!1}return!0}),t.cssStyle["text-align"]){case"center":delete t.cssStyle["text-align"],t.cssStyle["margin-left"]="auto",t.cssStyle["margin-right"]="auto";break;case"right":delete t.cssStyle["text` &&
             `-align"],t.cssStyle["margin-left"]="auto"}}parseTablePosition(e,t){var r=w.lengthAttr(e,"topFromText"),a=w.lengthAttr(e,"bottomFromText"),s=w.lengthAttr(e,"rightFromText"),n=w.lengthAttr(e,"leftFromTe` &&
             `xt");t.cssStyle.float="left",t.cssStyle["margin-bottom"]=ze.addSize(t.cssStyle["margin-bottom"],a),t.cssStyle["margin-left"]=ze.addSize(t.cssStyle["margin-left"],n),t.cssStyle["margin-right"]=ze.addSi` &&
             `ze(t.cssStyle["margin-right"],s),t.cssStyle["margin-top"]=ze.addSize(t.cssStyle["margin-top"],r)}parseTableRow(e){var t={type:B.Row,children:[]};for(const r of w.elements(e))switch(r.localName){case"t` &&
             `c":t.children.push(this.parseTableCell(r));break;case"trPr":case"tblPrEx":this.parseTableRowProperties(r,t)}return t}parseTableRowProperties(e,t){t.cssStyle=this.parseDefaultProperties(e,{},null,e=>{s` &&
             `witch(e.localName){case"cnfStyle":t.className=ze.classNameOfCnfStyle(e);break;case"tblHeader":t.isHeader=w.boolAttr(e,"val");break;case"gridBefore":t.gridBefore=w.intAttr(e,"val");break;case"gridAfter` &&
             `":t.gridAfter=w.intAttr(e,"val");break;default:return!1}return!0})}parseTableCell(e){var t={type:B.Cell,children:[]};for(const r of w.elements(e))switch(r.localName){case"tbl":t.children.push(this.par` &&
             `seTable(r));break;case"p":t.children.push(this.parseParagraph(r));break;case"tcPr":this.parseTableCellProperties(r,t)}return t}parseTableCellProperties(e,t){t.cssStyle=this.parseDefaultProperties(e,{}` &&
             `,null,e=>{switch(e.localName){case"gridSpan":t.span=w.intAttr(e,"val",null);break;case"vMerge":t.verticalMerge=w.attr(e,"val")??"continue";break;case"cnfStyle":t.className=ze.classNameOfCnfStyle(e);br` &&
             `eak;default:return!1}return!0}),this.parseTableCellVerticalText(e,t)}parseTableCellVerticalText(e,t){const r={btLr:{writingMode:"vertical-rl",transform:"rotate(180deg)"},lrTb:{writingMode:"vertical-lr` &&
             `",transform:"none"},tbRl:{writingMode:"vertical-rl",transform:"none"}};for(const a of w.elements(e))if("textDirection"===a.localName){const e=r[w.attr(a,"val")]||{writingMode:"horizontal-tb"};t.cssSty` &&
             `le["writing-mode"]=e.writingMode,t.cssStyle.transform=e.transform}}parseDefaultProperties(e,t=null,r=null,a=null){t=t||{};for(const s of w.elements(e))if(!a?.(s))switch(s.localName){case"jc":t["text-a` &&
             `lign"]=ze.valueOfJc(s);break;case"textAlignment":t["vertical-align"]=ze.valueOfTextAlignment(s);break;case"color":t.color=je.colorAttr(s,"val",null,Le);break;case"sz":t["font-size"]=t["min-height"]=w.` &&
             `lengthAttr(s,"val",d);break;case"shd":t["background-color"]=je.colorAttr(s,"fill",null,De);break;case"highlight":t["background-color"]=je.colorAttr(s,"val",null,Fe);break;case"vertAlign":break;case"po` &&
             `sition":t.verticalAlign=w.lengthAttr(s,"val",d);break;case"tcW":if(this.options.ignoreWidth)break;case"tblW":t.width=ze.valueOfSize(s,"w");break;case"trHeight":this.parseTrHeight(s,t);break;case"strik` &&
             `e":t["text-decoration"]=w.boolAttr(s,"val",!0)?"line-through":"none";break;case"b":t["font-weight"]=w.boolAttr(s,"val",!0)?"bold":"normal";break;case"i":t["font-style"]=w.boolAttr(s,"val",!0)?"italic"` &&
             `:"normal";break;case"caps":t["text-transform"]=w.boolAttr(s,"val",!0)?"uppercase":"none";break;case"smallCaps":t["font-variant"]=w.boolAttr(s,"val",!0)?"small-caps":"none";break;case"u":this.parseUnde` &&
             `rline(s,t);break;case"ind":case"tblInd":this.parseIndentation(s,t);break;case"rFonts":this.parseFont(s,t);break;case"tblBorders":this.parseBorderProperties(s,r||t);break;case"tblCellSpacing":t["border` &&
             `-spacing"]=ze.valueOfMargin(s),t["border-collapse"]="separate";break;case"pBdr":this.parseBorderProperties(s,t);break;case"bdr":t.border=ze.valueOfBorder(s);break;case"tcBorders":this.parseBorderPrope` &&
             `rties(s,t);break;case"vanish":w.boolAttr(s,"val",!0)&&(t.display="none");break;case"kern":case"noWrap":break;case"tblCellMar":case"tcMar":this.parseMarginProperties(s,r||t);break;case"tblLayout":t["ta` &&
             `ble-layout"]=ze.valueOfTblLayout(s);break;case"vAlign":t["vertical-align"]=ze.valueOfTextAlignment(s);break;case"spacing":"pPr"==e.localName&&this.parseSpacing(s,t);break;case"wordWrap":w.boolAttr(s,"` &&
             `val")&&(t["overflow-wrap"]="break-word");break;case"suppressAutoHyphens":t.hyphens=w.boolAttr(s,"val",!0)?"none":"auto";break;case"lang":t.$lang=w.attr(s,"val");break;case"rtl":case"bidi":w.boolAttr(s` &&
             `,"val",!0)&&(t.direction="rtl");break;case"bCs":case"iCs":case"szCs":case"tabs":case"outlineLvl":case"contextualSpacing":case"tblStyleColBandSize":case"tblStyleRowBandSize":case"webHidden":case"pageBr` &&
             `eakBefore":case"suppressLineNumbers":case"keepLines":case"keepNext":case"widowControl":case"noProof":break;default:this.options.debug&&console.warn(``DOCX: Unknown document element: ${e.localName}.${s` &&
             `.localName}``)}return t}parseUnderline(e,t){var r=w.attr(e,"val");if(null!=r){switch(r){case"dash":case"dashDotDotHeavy":case"dashDotHeavy":case"dashedHeavy":case"dashLong":case"dashLongHeavy":case"do` &&
             `tDash":case"dotDotDash":t["text-decoration"]="underline dashed";break;case"dotted":case"dottedHeavy":t["text-decoration"]="underline dotted";break;case"double":t["text-decoration"]="underline double";` &&
             `break;case"single":case"thick":case"words":t["text-decoration"]="underline";break;case"wave":case"wavyDouble":case"wavyHeavy":t["text-decoration"]="underline wavy";break;case"none":t["text-decoration"` &&
             `]="none"}var a=je.colorAttr(e,"color");a&&(t["text-decoration-color"]=a)}}parseFont(e,t){var r=[w.attr(e,"ascii"),ze.themeValue(e,"asciiTheme"),w.attr(e,"eastAsia")].filter(e=>e).map(e=>a(e));r.length` &&
             `>0&&(t["font-family"]=[...new Set(r)].join(", "))}parseIndentation(e,t){var r=w.lengthAttr(e,"firstLine"),a=w.lengthAttr(e,"hanging"),s=w.lengthAttr(e,"left"),n=w.lengthAttr(e,"start"),l=w.lengthAttr(` &&
             `e,"right"),o=w.lengthAttr(e,"end");r&&(t["text-indent"]=r),a&&(t["text-indent"]=``-${a}``),(s||n)&&(t["margin-inline-start"]=s||n),(l||o)&&(t["margin-inline-end"]=l||o)}parseSpacing(e,t){var r=w.lengt` &&
             `hAttr(e,"before"),a=w.lengthAttr(e,"after"),s=w.intAttr(e,"line",null),n=w.attr(e,"lineRule");if(r&&(t["margin-top"]=r),a&&(t["margin-bottom"]=a),null!==s)switch(n){case"auto":t["line-height"]=``${(s/` &&
             `240).toFixed(2)}``;break;case"atLeast":t["line-height"]=``calc(100% + ${s/20}pt)``;break;default:t["line-height"]=t["min-height"]=s/20+"pt"}}parseMarginProperties(e,t){for(const r of w.elements(e))swi` &&
             `tch(r.localName){case"left":t["padding-left"]=ze.valueOfMargin(r);break;case"right":t["padding-right"]=ze.valueOfMargin(r);break;case"top":t["padding-top"]=ze.valueOfMargin(r);break;case"bottom":t["pa` &&
             `dding-bottom"]=ze.valueOfMargin(r)}}parseTrHeight(e,t){w.attr(e,"hRule"),t.height=w.lengthAttr(e,"val")}parseBorderProperties(e,t){for(const r of w.elements(e))switch(r.localName){case"start":case"lef` &&
             `t":t["border-left"]=ze.valueOfBorder(r);break;case"end":case"right":t["border-right"]=ze.valueOfBorder(r);break;case"top":t["border-top"]=ze.valueOfBorder(r);break;case"bottom":t["border-bottom"]=ze.v` &&
             `alueOfBorder(r)}}}const _e=["black","blue","cyan","darkBlue","darkCyan","darkGray","darkGreen","darkMagenta","darkRed","darkYellow","green","lightGray","magenta","none","red","white","yellow"];class j` &&
             `e{static colorAttr(e,t,r=null,a="black"){var s=w.attr(e,t);if(s)return"auto"==s?a:_e.includes(s)?s:``#${s}``;var n=w.attr(e,"themeColor");return n?``var(--docx-${n}-color)``:r}}class ze{static themeVa` &&
             `lue(e,t){var r=w.attr(e,t);return r?``var(--docx-${r}-font)``:null}static valueOfSize(e,t){var r=u;switch(w.attr(e,"type")){case"dxa":break;case"pct":r=b;break;case"auto":return"auto"}return w.lengthA` &&
             `ttr(e,t,r)}static valueOfMargin(e){return w.lengthAttr(e,"w")}static valueOfBorder(e){var t=ze.parseBorderType(w.attr(e,"val"));if("none"==t)return"none";var r=je.colorAttr(e,"color");return``${w.leng`.
    result = result &&
             `thAttr(e,"sz",g)} ${t} ${"auto"==r?$e:r}``}static parseBorderType(e){switch(e){case"single":case"dashDotStroked":case"thick":case"thickThinLargeGap":case"thickThinMediumGap":case"thickThinSmallGap":ca` &&
             `se"thinThickLargeGap":case"thinThickMediumGap":case"thinThickSmallGap":case"thinThickThinLargeGap":case"thinThickThinMediumGap":case"thinThickThinSmallGap":case"threeDEmboss":case"threeDEngrave":case"` &&
             `wave":return"solid";case"dashed":case"dashSmallGap":return"dashed";case"dotDash":case"dotDotDash":case"dotted":return"dotted";case"double":case"doubleWave":case"triple":return"double";case"inset":retu` &&
             `rn"inset";case"nil":case"none":return"none";case"outset":return"outset"}return"solid"}static valueOfTblLayout(e){return"fixed"==w.attr(e,"val")?"fixed":"auto"}static classNameOfCnfStyle(e){const t=w.a` &&
             `ttr(e,"val"),r=["first-row","last-row","first-col","last-col","odd-col","even-col","odd-row","even-row","ne-cell","nw-cell","se-cell","sw-cell"];if(t)return r.filter((e,r)=>"1"==t[r]).join(" ");const ` &&
             `a=["firstRow","lastRow","firstColumn","lastColumn","oddVBand","evenVBand","oddHBand","evenHBand","firstRowLastColumn","firstRowFirstColumn","lastRowLastColumn","lastRowFirstColumn"];return r.filter((t` &&
             `,r)=>w.boolAttr(e,a[r])).join(" ")}static valueOfJc(e){var t=w.attr(e,"val");switch(t){case"start":case"left":return"left";case"center":return"center";case"end":case"right":return"right";case"both":re` &&
             `turn"justify"}return t}static valueOfVertAlign(e,t=!1){var r=w.attr(e,"val");switch(r){case"subscript":return"sub";case"superscript":return t?"sup":"super"}return t?null:r}static valueOfTextAlignment(` &&
             `e){var t=w.attr(e,"val");switch(t){case"auto":case"baseline":return"baseline";case"top":return"top";case"center":return"middle";case"bottom":return"bottom"}return t}static addSize(e,t){return null==e?` &&
             `t:null==t?e:``calc(${e} + ${t})``}static classNameOftblLook(e){const t=w.hexAttr(e,"val",0);let r="";return(w.boolAttr(e,"firstRow")||32&t)&&(r+=" first-row"),(w.boolAttr(e,"lastRow")||64&t)&&(r+=" la` &&
             `st-row"),(w.boolAttr(e,"firstColumn")||128&t)&&(r+=" first-col"),(w.boolAttr(e,"lastColumn")||256&t)&&(r+=" last-col"),(w.boolAttr(e,"noHBand")||512&t)&&(r+=" no-hband"),(w.boolAttr(e,"noVBand")||1024` &&
             `&t)&&(r+=" no-vband"),r.trim()}}const Ve={pos:0,leader:"none",style:"left"};function We(e,t,r,a=.75){const s=e.closest("p"),n=e.getBoundingClientRect(),l=s.getBoundingClientRect(),o=getComputedStyle(s` &&
             `),i=t?.length>0?t.map(e=>({pos:Xe(e.position),leader:e.leader,style:e.style})).sort((e,t)=>e.pos-t.pos):[Ve],c=i[i.length-1],h=l.width*a,m=Xe(r);let u=c.pos+m;if(u<h)for(;u<h&&i.length<50;u+=m)i.push(` &&
             `{...Ve,pos:u});const p=parseFloat(o.marginLeft),d=l.left+p,g=(n.left-d)*a,f=i.find(e=>"clear"!=e.style&&e.pos>g);if(null==f)return;let b=1;if("right"==f.style||"center"==f.style){const t=Array.from(s.` &&
             `querySelectorAll(``.${e.className}``)),r=t.indexOf(e)+1,n=document.createRange();n.setStart(e,1),r<t.length?n.setEndBefore(t[r]):n.setEndAfter(s);const o="center"==f.style?.5:1,i=n.getBoundingClientRe` &&
             `ct(),c=i.left+o*i.width-(l.left-p);b=f.pos-c*a}else b=f.pos-g;switch(e.innerHTML="&nbsp;",e.style.textDecoration="inherit",e.style.wordSpacing=``${b.toFixed(0)}pt``,f.leader){case"dot":case"middleDot"` &&
             `:e.style.textDecoration="underline",e.style.textDecorationStyle="dotted";break;case"hyphen":case"heavy":case"underscore":e.style.textDecoration="underline"}}function Xe(e){return parseFloat(e)}var Ge;` &&
             `function Ue(e){if(i(e))return document.createTextNode(e);if(e instanceof Node)return e;const{ns:t,tagName:r,className:a,style:s,children:n,...l}=e;if("#fragment"===r){const e=document.createDocumentFr` &&
             `agment();return n&&n.forEach(t=>e.appendChild(Ue(t))),e}if("#comment"===r)return document.createComment(n?n[0]:"");const o=t?document.createElementNS(t,r):document.createElement(r);if(a&&o.setAttribut` &&
             `e("class",a),s&&(i(s)?o.setAttribute("style",s):Object.assign(o.style,s)),l)for(const[e,t]of Object.entries(l))void 0!==t&&(o[e]=t);return n&&n.forEach(e=>o.appendChild(Ue(e))),o}!function(e){e.html="` &&
             `http://www.w3.org/1999/xhtml",e.svg="http://www.w3.org/2000/svg",e.mathML="http://www.w3.org/1998/Math/MathML"}(Ge||(Ge={}));class qe{constructor(){this.className="docx",this.styleMap={},this.currentP` &&
             `art=null,this.tableVerticalMerges=[],this.currentVerticalMerge=null,this.tableCellPositions=[],this.currentCellPosition=null,this.footnoteMap={},this.endnoteMap={},this.currentEndnoteIds=[],this.usedH` &&
             `ederFooterParts=[],this.currentTabs=[],this.commentMap={},this.tasks=[],this.postRenderTasks=[],this.h=Ue}async render(e,t){this.document=e,this.options=t,this.className=t.className,this.rootSelector=` &&
             `t.inWrapper?``.${this.className}-wrapper``:":root",this.h=t.h??Ue,this.styleMap=null,this.tasks=[],this.options.renderComments&&globalThis.Highlight&&(this.commentHighlight=new Highlight);const r=[...` &&
             `this.renderDefaultStyle()];e.themePart&&r.push(...this.renderTheme(e.themePart)),null!=e.stylesPart&&(this.styleMap=this.processStyles(e.stylesPart.styles),r.push(...this.renderStyles(e.stylesPart.sty` &&
             `les))),e.numberingPart&&(this.prodessNumberings(e.numberingPart.domNumberings),r.push(...await this.renderNumbering(e.numberingPart.domNumberings))),e.footnotesPart&&(this.footnoteMap=l(e.footnotesPar` &&
             `t.notes,e=>e.id)),e.endnotesPart&&(this.endnoteMap=l(e.endnotesPart.notes,e=>e.id)),e.settingsPart&&(this.defaultTabSize=e.settingsPart.settings?.defaultTabStop),!t.ignoreFonts&&e.fontTablePart&&r.pus` &&
             `h(...await this.renderFontTable(e.fontTablePart));var a=this.renderSections(e.documentPart.body);return this.options.inWrapper?r.push(this.renderWrapper(a)):r.push(...a),this.commentHighlight&&t.rende` &&
             `rComments&&CSS.highlights.set(``${this.className}-comments``,this.commentHighlight),this.postRenderTasks.forEach(e=>e()),await Promise.allSettled(this.tasks),this.refreshTabStops(),r}renderTheme(e){co` &&
             `nst t={},r=e.theme?.fontScheme;r&&(r.majorFont&&(t["--docx-majorHAnsi-font"]=r.majorFont.latinTypeface),r.minorFont&&(t["--docx-minorHAnsi-font"]=r.minorFont.latinTypeface));const a=e.theme?.colorSche` &&
             `me;if(a)for(let[e,r]of Object.entries(a.colors))t[``--docx-${e}-color``]=``#${r}``;const s=this.styleToString(``.${this.className}``,t);return[this.h({tagName:"#comment",children:["docxjs document the` &&
             `me values"]}),this.h({tagName:"style",children:[s]})]}async renderFontTable(e){const t=[];for(let r of e.fonts)for(let e of r.embedFontRefs)try{const s=await this.document.loadFont(e.id,e.key),n={"fon` &&
             `t-family":a(r.name),src:``url(${s})``};"bold"!=e.type&&"boldItalic"!=e.type||(n["font-weight"]="bold"),"italic"!=e.type&&"boldItalic"!=e.type||(n["font-style"]="italic"),t.push(this.h({tagName:"#comme` &&
             `nt",children:[``docxjs ${r.name} font``]})),t.push(this.h({tagName:"style",children:[this.styleToString("@font-face",n)]}))}catch(t){this.options.debug&&console.warn(``Can't load font with id ${e.id} ` &&
             `and key ${e.key}``)}return t}processStyleName(e){return e?``${this.className}_${function(e){return e?.replace(/[ .]+/g,"-").replace(/[&]+/g,"and").toLowerCase()}(e)}``:this.className}processStyles(e){` &&
             `const t=l(e.filter(e=>null!=e.id),e=>e.id);for(const a of e.filter(e=>e.basedOn)){var r=t[a.basedOn];if(r){a.paragraphProps=c(a.paragraphProps,r.paragraphProps),a.runProps=c(a.runProps,r.runProps);for` &&
             `(const e of r.styles){const t=a.styles.find(t=>t.target==e.target);t?this.copyStyleProperties(e.values,t.values):a.styles.push({...e,values:{...e.values}})}}else this.options.debug&&console.warn(``Can` &&
             `'t find base style ${a.basedOn}``)}for(let t of e)t.cssName=this.processStyleName(t.id);return t}prodessNumberings(e){for(let t of e.filter(e=>e.pStyleName)){const e=this.findStyle(t.pStyleName);e?.pa` &&
             `ragraphProps?.numbering&&(e.paragraphProps.numbering.level=t.level)}}processElement(e){if(e.children)for(var t of e.children)t.parent=e,t.type==B.Table?this.processTable(t):this.processElement(t)}proc` &&
             `essTable(e){for(var t of e.children)for(var r of t.children)r.cssStyle=this.copyStyleProperties(e.cellStyle,r.cssStyle,["border-left","border-right","border-top","border-bottom","padding-left","paddin` &&
             `g-right","padding-top","padding-bottom"]),this.processElement(r)}copyStyleProperties(e,t,r=null){if(!e)return t;for(var a of(null==t&&(t={}),null==r&&(r=Object.getOwnPropertyNames(e)),r))e.hasOwnPrope` &&
             `rty(a)&&!t.hasOwnProperty(a)&&(t[a]=e[a]);return t}createPageElement(e,t,r){const a={...r};return t&&(t.pageMargins&&(a.paddingLeft=t.pageMargins.left,a.paddingRight=t.pageMargins.right,a.paddingTop=t` &&
             `.pageMargins.top,a.paddingBottom=t.pageMargins.bottom),t.pageSize&&(this.options.ignoreWidth||(a.width=t.pageSize.width),this.options.ignoreHeight||(a.minHeight=t.pageSize.height))),this.h({tagName:"s` &&
             `ection",className:e,style:a})}createSectionContent(e){const t={};return e.columns&&e.columns.numberOfColumns&&(t.columnCount=``${e.columns.numberOfColumns}``,t.columnGap=e.columns.space,e.columns.sepa` &&
             `rator&&(t.columnRule="1px solid black")),this.h({tagName:"article",style:t})}renderSections(e){const t=[];this.processElement(e);const r=this.splitBySection(e.children,e.props),a=this.groupByPageBreak` &&
             `s(r);let s=null;for(let r=0,l=a.length;r<l;r++){this.currentFootnoteIds=[];let o=a[r][0].sectProps;const i=this.createPageElement(this.className,o,e.cssStyle);this.options.renderHeaders&&this.renderHe` &&
             `aderFooter(o.headerRefs,o,t.length,s!=o,i);for(const e of a[r]){var n=this.createSectionContent(e.sectProps);this.renderElements(e.elements,n),i.appendChild(n),o=e.sectProps}if(this.options.renderFoot` &&
             `notes){const e=this.renderNotes(this.currentFootnoteIds,this.footnoteMap);e&&i.appendChild(e)}if(this.options.renderEndnotes&&r==l-1){const e=this.renderNotes(this.currentEndnoteIds,this.endnoteMap);e` &&
             `&&i.appendChild(e)}this.options.renderFooters&&this.renderHeaderFooter(o.footerRefs,o,t.length,s!=o,i),t.push(i),s=o}return t}renderHeaderFooter(e,t,r,a,s){if(!e)return;const n=this.document.settingsP` &&
             `art?.settings?.evenAndOddHeaders??!1;var l=(t.titlePage&&a?e.find(e=>"first"==e.type):null)??(r%2==1&&n?e.find(e=>"even"==e.type):null)??e.find(e=>"default"==e.type),o=l&&this.document.findPartByRelId` &&
             `(l.id,this.document.documentPart);if(o){this.currentPart=o,this.usedHederFooterParts.includes(o.path)||(this.processElement(o.rootElement),this.usedHederFooterParts.push(o.path));const[e]=this.renderE` &&
             `lements([o.rootElement],s);t?.pageMargins&&(o.rootElement.type===B.Header?(e.style.marginTop=``calc(${t.pageMargins.header} - ${t.pageMargins.top})``,e.style.minHeight=``calc(${t.pageMargins.top} - ${` &&
             `t.pageMargins.header})``):o.rootElement.type===B.Footer&&(e.style.marginBottom=``calc(${t.pageMargins.footer} - ${t.pageMargins.bottom})``,e.style.minHeight=``calc(${t.pageMargins.bottom} - ${t.pageMa` &&
             `rgins.footer})``)),this.currentPart=null}}isPageBreakElement(e){return e.type==B.Break&&("lastRenderedPageBreak"==e.break?!this.options.ignoreLastRenderedPageBreak:"page"==e.break)}isPageBreakSection(` &&
             `e,t){return!!e&&(!!t&&(e.pageSize?.orientation!=t.pageSize?.orientation||e.pageSize?.width!=t.pageSize?.width||e.pageSize?.height!=t.pageSize?.height))}splitBySection(e,t){var r={sectProps:null,elemen` &&
             `ts:[],pageBreak:!1},a=[r];for(let t of e){if(t.type==B.Paragraph){const e=t,n=this.findStyle(e.styleName);(e.pageBreakBefore||n?.paragraphProps?.pageBreakBefore)&&(r.sectProps=s,r.pageBreak=!0,r={sect` &&
             `Props:null,elements:[],pageBreak:!1},a.push(r))}if(r.elements.push(t),t.type==B.Paragraph){const e=t;var s=e.sectionProps,n=-1,l=-1;if(this.options.breakPages&&e.children&&(n=e.children.findIndex(e=>-` &&
             `1!=(l=e.children?.findIndex(this.isPageBreakElement.bind(this))??-1))),(s||-1!=n)&&(r.sectProps=s,r.pageBreak=-1!=n,r={sectProps:null,elements:[],pageBreak:!1},a.push(r)),-1!=n){let a=e.children[n],s=` &&
             `l<a.children.length-1;if(n<e.children.length-1||s){var o=t.children,i={...t,children:o.slice(n)};if(t.children=o.slice(0,n),r.elements.push(i),s){let e=a.children,r={...a,children:e.slice(0,l)};t.chil` &&
             `dren.push(r),a.children=e.slice(l)}}}}}let c=null;for(let e=a.length-1;e>=0;e--)null==a[e].sectProps?a[e].sectProps=c??t:c=a[e].sectProps;return a}groupByPageBreaks(e){let t,r=[];const a=[r];for(let s` &&
             ` of e)r.push(s),(this.options.ignoreLastRenderedPageBreak||s.pageBreak||this.isPageBreakSection(t,s.sectProps))&&a.push(r=[]),t=s.sectProps;return a.filter(e=>e.length>0)}renderWrapper(e){return this.` &&
             `h({tagName:"div",className:``${this.className}-wrapper``,children:e})}renderDefaultStyle(){var e=this.className,t=``\n.${e}-wrapper { background: gray; padding: 30px; padding-bottom: 0px; display: fle` &&
             `x; flex-flow: column; align-items: center; } \n.${e}-wrapper>section.${e} { background: white; box-shadow: 0 0 10px rgba(0, 0, 0, 0.5); margin-bottom: 30px; }``;this.options.hideWrapperOnPrint&&(t=``@` &&
             `media not print { ${t} }``);var r=``${t}\n.${e} { color: black; hyphens: auto; text-underline-position: from-font; }\nsection.${e} { box-sizing: border-box; display: flex; flex-flow: column nowrap; po` &&
             `sition: relative; overflow: hidden; }\nsection.${e}>article { margin-bottom: auto; z-index: 1; }\nsection.${e}>footer { z-index: 1; }\n.${e} table { border-collapse: collapse; }\n.${e} table td, .${e}` &&
             ` table th { vertical-align: top; }\n.${e} p { margin: 0pt; min-height: 1em; }\n.${e} span { white-space: pre-wrap; overflow-wrap: break-word; }\n.${e} a { color: inherit; text-decoration: inherit; }\n` &&
             `.${e} svg { fill: transparent; }\n``;return this.options.renderComments&&(r+=``\n.${e}-comment-ref { cursor: default; }\n.${e}-comment-popover { display: none; z-index: 1000; padding: 0.5rem; backgrou` &&
             `nd: white; position: absolute; box-shadow: 0 0 0.25rem rgba(0, 0, 0, 0.25); width: 30ch; }\n.${e}-comment-ref:hover~.${e}-comment-popover { display: block; }\n.${e}-comment-author,.${e}-comment-date {` &&
             ` font-size: 0.875rem; color: #888; }\n``),[this.h({tagName:"#comment",children:["docxjs library predefined styles"]}),this.h({tagName:"style",children:[r]})]}async renderNumbering(e){var t="",r=[];for` &&
             `(var a of e){var s=``p.${this.numberingClass(a.id,a.level)}``,n="none";if(a.bullet){let e=``--${this.className}-${a.bullet.src}``.toLowerCase();t+=this.styleToString(``${s}:before``,{content:"' '",dis` &&
             `play:"inline-block",background:``var(${e})``},a.bullet.style);try{const r=await this.document.loadNumberingImage(a.bullet.src);t+=``${this.rootSelector} { ${e}: url(${r}) }``}catch(e){this.options.deb` &&
             `ug&&console.warn(``Can't load numbering image with src ${a.bullet.src}``)}}else if(a.levelText){let e=this.numberingCounter(a.id,a.level);const n=e+" "+(a.start-1);a.level>0&&(t+=this.styleToString(``` &&
             `p.${this.numberingClass(a.id,a.level-1)}``,{"counter-set":n})),r.push(n),t+=this.styleToString(``${s}:before``,{content:this.levelTextToContent(a.levelText,a.suff,a.id,this.numFormatToCssValue(a.forma` &&
             `t)),"counter-increment":e,...a.rStyle})}else n=this.numFormatToCssValue(a.format);t+=this.styleToString(s,{display:"list-item","list-style-position":"inside","list-style-type":n,...a.pStyle})}return r` &&
             `.length>0&&(t+=this.styleToString(this.rootSelector,{"counter-reset":r.join(" ")})),[this.h({tagName:"#comment",children:["docxjs document numbering styles"]}),this.h({tagName:"style",children:[t]})]}` &&
             `renderStyles(e){var t="";const r=this.styleMap,a=l(e.filter(e=>e.isDefault),e=>e.target);for(const l of e){var s=l.styles;if(l.linked){var n=l.linked&&r[l.linked];n?s=s.concat(n.styles):this.options.d` &&
             `ebug&&console.warn(``Can't find linked style ${l.linked}``)}for(const e of s){var o=``${l.target??""}.${l.cssName}``;l.target!=e.target&&(o+=`` ${e.target}``),a[l.target]==l&&(o=``.${this.className} $` &&
             `{l.target}, ``+o),t+=this.styleToString(o,e.values)}}return[this.h({tagName:"#comment",children:["docxjs document styles"]}),this.h({tagName:"style",children:[t]})]}renderNotes(e,t){var r=e.map(e=>t[e` &&
             `]).filter(e=>e);if(r.length>0)return this.h({tagName:"ol",children:this.renderElements(r)})}renderElement(e){switch(e.type){case B.Paragraph:return this.renderParagraph(e);case B.BookmarkStart:return `.
    result = result &&
             `this.renderBookmarkStart(e);case B.BookmarkEnd:return null;case B.Run:return this.renderRun(e);case B.Table:return this.renderTable(e);case B.Row:return this.renderTableRow(e);case B.Cell:return this.` &&
             `renderTableCell(e);case B.Hyperlink:return this.renderHyperlink(e);case B.SmartTag:return this.renderSmartTag(e);case B.Drawing:return this.renderDrawing(e);case B.Image:return this.renderImage(e);cas` &&
             `e B.Text:case B.Text:return this.renderText(e);case B.DeletedText:return this.renderDeletedText(e);case B.Tab:return this.renderTab(e);case B.Symbol:return this.renderSymbol(e);case B.Break:return thi` &&
             `s.renderBreak(e);case B.Footer:return this.renderContainer(e,"footer");case B.Header:return this.renderContainer(e,"header");case B.Footnote:case B.Endnote:return this.renderContainer(e,"li");case B.F` &&
             `ootnoteReference:return this.renderFootnoteReference(e);case B.EndnoteReference:return this.renderEndnoteReference(e);case B.NoBreakHyphen:return this.h({tagName:"wbr"});case B.VmlPicture:return this.` &&
             `renderVmlPicture(e);case B.VmlElement:return this.renderVmlElement(e);case B.MmlMath:return this.renderContainerNS(e,Ge.mathML,"math",{xmlns:Ge.mathML});case B.MmlMathParagraph:return this.renderConta` &&
             `iner(e,"span");case B.MmlFraction:return this.renderContainerNS(e,Ge.mathML,"mfrac");case B.MmlBase:return this.renderContainerNS(e,Ge.mathML,e.parent.type==B.MmlMatrixRow?"mtd":"mrow");case B.MmlNume` &&
             `rator:case B.MmlDenominator:case B.MmlFunction:case B.MmlLimit:case B.MmlBox:return this.renderContainerNS(e,Ge.mathML,"mrow");case B.MmlGroupChar:return this.renderMmlGroupChar(e);case B.MmlLimitLowe` &&
             `r:return this.renderContainerNS(e,Ge.mathML,"munder");case B.MmlMatrix:return this.renderContainerNS(e,Ge.mathML,"mtable");case B.MmlMatrixRow:return this.renderContainerNS(e,Ge.mathML,"mtr");case B.M` &&
             `mlRadical:return this.renderMmlRadical(e);case B.MmlSuperscript:return this.renderContainerNS(e,Ge.mathML,"msup");case B.MmlSubscript:return this.renderContainerNS(e,Ge.mathML,"msub");case B.MmlDegree` &&
             `:case B.MmlSuperArgument:case B.MmlSubArgument:return this.renderContainerNS(e,Ge.mathML,"mn");case B.MmlFunctionName:return this.renderContainerNS(e,Ge.mathML,"ms");case B.MmlDelimiter:return this.re` &&
             `nderMmlDelimiter(e);case B.MmlRun:return this.renderMmlRun(e);case B.MmlNary:return this.renderMmlNary(e);case B.MmlPreSubSuper:return this.renderMmlPreSubSuper(e);case B.MmlBar:return this.renderMmlB` &&
             `ar(e);case B.MmlEquationArray:return this.renderMllList(e);case B.Inserted:return this.renderInserted(e);case B.Deleted:return this.renderDeleted(e);case B.CommentRangeStart:return this.renderCommentR` &&
             `angeStart(e);case B.CommentRangeEnd:return this.renderCommentRangeEnd(e);case B.CommentReference:return this.renderCommentReference(e);case B.AltChunk:return this.renderAltChunk(e)}return null}renderE` &&
             `lements(e,t){if(null==e)return null;var r=e.flatMap(e=>this.renderElement(e)).filter(e=>null!=e);return t&&r.forEach(e=>t.appendChild(i(e)?document.createTextNode(e):e)),r}renderContainer(e,t,r){retur` &&
             `n this.h({tagName:t,children:this.renderElements(e.children),...r})}renderContainerNS(e,t,r,a){return this.h({ns:t,tagName:r,children:this.renderElements(e.children),...a})}renderParagraph(e){var t=th` &&
             `is.toHTML(e,Ge.html,"p");const r=this.findStyle(e.styleName);e.tabs??(e.tabs=r?.paragraphProps?.tabs);const a=e.numbering??r?.paragraphProps?.numbering;return a&&t.classList.add(this.numberingClass(a.` &&
             `id,a.level)),t}renderHyperlink(e){const t=this.toH(e,Ge.html,"a");if(t.href="",e.id){const r=this.document.documentPart.rels.find(t=>t.id==e.id&&"External"===t.targetMode);t.href=r?.target??t.href}ret` &&
             `urn e.anchor&&(t.href+=``#${e.anchor}``),this.h(t)}renderSmartTag(e){return this.renderContainer(e,"span")}renderCommentRangeStart(e){if(!this.options.renderComments)return null;const t=new Range;this` &&
             `.commentHighlight?.add(t);const r=this.h({tagName:"#comment",children:[``start of comment #${e.id}``]});return this.later(()=>t.setStart(r,0)),this.commentMap[e.id]=t,r}renderCommentRangeEnd(e){if(!th` &&
             `is.options.renderComments)return null;const t=this.commentMap[e.id],r=this.h({tagName:"#comment",children:[``end of comment #${e.id}``]});return this.later(()=>t?.setEnd(r,0)),r}renderCommentReference` &&
             `(e){if(!this.options.renderComments)return null;var t=this.document.commentsPart?.commentMap[e.id];if(!t)return null;const r=this.h({tagName:"span",className:``${this.className}-comment-ref``,children` &&
             `:["\u{1f4ac}"]}),a=this.h({tagName:"div",className:``${this.className}-comment-popover``,children:[this.h({tagName:"div",className:``${this.className}-comment-author``,children:[t.author]}),this.h({ta` &&
             `gName:"div",className:``${this.className}-comment-date``,children:[new Date(t.date).toLocaleString()]}),...this.renderElements(t.children)]});return this.h({tagName:"#fragment",children:[this.h({tagNa` &&
             `me:"#comment",children:[``comment #${t.id} by ${t.author} on ${t.date}``]}),r,a]})}renderAltChunk(e){if(!this.options.renderAltChunks)return null;var t=this.h({tagName:"iframe"});return this.tasks.pus` &&
             `h(this.document.loadAltChunk(e.id,this.currentPart).then(e=>{t.srcdoc=e})),t}renderDrawing(e){var t=this.toHTML(e,Ge.html,"div");return t.style.display="inline-block",t.style.position="relative",t.sty` &&
             `le.textIndent="0px",t}renderImage(e){let t=this.toHTML(e,Ge.html,"img",[]),r=e.cssStyle?.transform;if(e.srcRect&&e.srcRect.some(e=>0!=e)){var[a,s,n,l]=e.srcRect;r=``scale(${1/(1-a-n)}, ${1/(1-s-l)})``` &&
             `,t.style["clip-path"]=``rect(${(100*s).toFixed(2)}% ${(100*(1-n)).toFixed(2)}% ${(100*(1-l)).toFixed(2)}% ${(100*a).toFixed(2)}%)``}return e.rotation&&(r=``rotate(${e.rotation}deg) ${r??""}``),t.style` &&
             `.transform=r?.trim(),this.document&&this.tasks.push(this.document.loadDocumentImage(e.src,this.currentPart).then(e=>{t.src=e})),t}renderText(e){return this.h(e.text)}renderDeletedText(e){return this.o` &&
             `ptions.renderChanges?this.renderText(e):null}renderBreak(e){return"textWrapping"==e.break?this.h({tagName:"br"}):null}renderInserted(e){return this.options.renderChanges?this.renderChange(e,"ins"):thi` &&
             `s.renderElements(e.children)}renderDeleted(e){return this.options.renderChanges?this.renderChange(e,"del"):null}renderChange(e,t){return this.renderContainer(e,t,{dateTime:e.date})}renderSymbol(e){ret` &&
             `urn this.h({tagName:"span",children:[String.fromCharCode(e.char)],style:{fontFamily:e.font}})}renderFootnoteReference(e){return this.currentFootnoteIds.push(e.id),this.h({tagName:"sup",children:[``${t` &&
             `his.currentFootnoteIds.length}``]})}renderEndnoteReference(e){return this.currentEndnoteIds.push(e.id),this.h({tagName:"sup",children:[``${this.currentEndnoteIds.length}``]})}renderTab(e){var t=this.h` &&
             `({tagName:"span",children:["\u2003"]});if(this.options.experimental){t.className=this.tabStopClass();var r=function(e,t){var r=e.parent;for(;null!=r&&r.type!=t;)r=r.parent;return r}(e,B.Paragraph)?.ta` &&
             `bs;this.currentTabs.push({stops:r,span:t})}return t}renderBookmarkStart(e){return this.h({tagName:"span",id:e.name})}renderRun(e){if(e.fieldRun)return null;let t=this.renderElements(e.children);e.vert` &&
             `icalAlign&&(t=[this.h({tagName:e.verticalAlign,children:this.renderElements(e.children)})]);const r=this.toHTML(e,Ge.html,"span",t);return e.id&&(r.id=e.id),r}renderTable(e){this.tableCellPositions.pu` &&
             `sh(this.currentCellPosition),this.tableVerticalMerges.push(this.currentVerticalMerge),this.currentVerticalMerge={},this.currentCellPosition={col:0,row:0};const t=[];return e.columns&&t.push(this.rende` &&
             `rTableColumns(e.columns)),t.push(...this.renderElements(e.children)),this.currentVerticalMerge=this.tableVerticalMerges.pop(),this.currentCellPosition=this.tableCellPositions.pop(),this.toHTML(e,Ge.ht` &&
             `ml,"table",t)}renderTableColumns(e){const t=e.map(e=>this.h({tagName:"col",style:{width:e.width}}));return this.h({tagName:"colgroup",children:t})}renderTableRow(e){this.currentCellPosition.col=0;cons` &&
             `t t=[];return e.gridBefore&&t.push(this.renderTableCellPlaceholder(e.gridBefore)),t.push(...this.renderElements(e.children)),e.gridAfter&&t.push(this.renderTableCellPlaceholder(e.gridAfter)),this.curr` &&
             `entCellPosition.row++,this.toHTML(e,Ge.html,"tr",t)}renderTableCellPlaceholder(e){return this.h({tagName:"td",colSpan:e,style:{border:"none"}})}renderTableCell(e){let t=this.toHTML(e,Ge.html,"td");con` &&
             `st r=this.currentCellPosition.col;return e.verticalMerge?"restart"==e.verticalMerge?(this.currentVerticalMerge[r]=t,t.rowSpan=1):this.currentVerticalMerge[r]&&(this.currentVerticalMerge[r].rowSpan+=1,` &&
             `t.style.display="none"):this.currentVerticalMerge[r]=null,e.span&&(t.colSpan=e.span),this.currentCellPosition.col+=t.colSpan,t}renderVmlPicture(e){return this.renderContainer(e,"div")}renderVmlElement` &&
             `(e){var t=this.h({ns:Ge.svg,tagName:"svg",style:e.cssStyleText});const r=this.renderVmlChildElement(e);return e.imageHref?.id&&this.tasks.push(this.document?.loadDocumentImage(e.imageHref.id,this.curr` &&
             `entPart).then(e=>r.setAttribute("href",e))),t.appendChild(r),requestAnimationFrame(()=>{const e=t.firstElementChild.getBBox();t.setAttribute("width",``${Math.ceil(e.x+e.width)}``),t.setAttribute("heig` &&
             `ht",``${Math.ceil(e.y+e.height)}``)}),t}renderVmlChildElement(e){const t=this.createSvgElement(e.tagName);Object.entries(e.attrs).forEach(([e,r])=>t.setAttribute(e,r));for(let r of e.children)r.type==` &&
             `B.VmlElement?t.appendChild(this.renderVmlChildElement(r)):t.appendChild(...h(this.renderElement(r)));return t}renderMmlRadical(e){const t=e.children.find(e=>e.type==B.MmlBase);if(e.props?.hideDegree)r` &&
             `eturn this.createMathMLElement("msqrt",null,this.renderElements([t]));const r=e.children.find(e=>e.type==B.MmlDegree);return this.createMathMLElement("mroot",null,this.renderElements([t,r]))}renderMml` &&
             `Delimiter(e){const t=[];return t.push(this.createMathMLElement("mo",null,[e.props.beginChar??"("])),t.push(...this.renderElements(e.children)),t.push(this.createMathMLElement("mo",null,[e.props.endCha` &&
             `r??")"])),this.createMathMLElement("mrow",null,t)}renderMmlNary(e){const t=[],r=l(e.children,e=>e.type),a=r[B.MmlSuperArgument],s=r[B.MmlSubArgument],n=a?this.createMathMLElement("mo",null,h(this.rend` &&
             `erElement(a))):null,o=s?this.createMathMLElement("mo",null,h(this.renderElement(s))):null,i=this.createMathMLElement("mo",null,[e.props?.char??"\u222b"]);return n||o?t.push(this.createMathMLElement("m` &&
             `underover",null,[i,o,n])):n?t.push(this.createMathMLElement("mover",null,[i,n])):o?t.push(this.createMathMLElement("munder",null,[i,o])):t.push(i),t.push(...this.renderElements(r[B.MmlBase].children))` &&
             `,this.createMathMLElement("mrow",null,t)}renderMmlPreSubSuper(e){const t=[],r=l(e.children,e=>e.type),a=r[B.MmlSuperArgument],s=r[B.MmlSubArgument],n=a?this.createMathMLElement("mo",null,h(this.render` &&
             `Element(a))):null,o=s?this.createMathMLElement("mo",null,h(this.renderElement(s))):null,i=this.createMathMLElement("mo",null);return t.push(this.createMathMLElement("msubsup",null,[i,o,n])),t.push(...` &&
             `this.renderElements(r[B.MmlBase].children)),this.createMathMLElement("mrow",null,t)}renderMmlGroupChar(e){const t="bot"===e.props.verticalJustification?"mover":"munder",r=this.renderContainerNS(e,Ge.m` &&
             `athML,t);return e.props.char&&r.appendChild(this.createMathMLElement("mo",null,[e.props.char])),r}renderMmlBar(e){const t={};switch(e.props.position){case"top":t.textDecoration="overline";break;case"b` &&
             `ottom":t.textDecoration="underline"}return this.renderContainerNS(e,Ge.mathML,"mrow",{style:t})}renderMmlRun(e){return this.toHTML(e,Ge.mathML,"ms")}renderMllList(e){const t=this.renderElements(e.chil` &&
             `dren).map(e=>this.createMathMLElement("mtr",null,[this.createMathMLElement("mtd",null,[e])]));return this.toHTML(e,Ge.mathML,"mtable",t)}toH(e,t,r,a=null){const{$lang:s,...n}=e.cssStyle??{};return{ns:` &&
             `t,tagName:r,className:function(...e){return e.filter(Boolean).join(" ")}(e.className,e.styleName&&this.processStyleName(e.styleName)),lang:s,style:n,children:a??this.renderElements(e.children)}}toHTML` &&
             `(e,t,r,a=null){return this.h(this.toH(e,t,r,a))}findStyle(e){return e&&this.styleMap?.[e]}numberingClass(e,t){return``${this.className}-num-${e}-${t}``}tabStopClass(){return``${this.className}-tab-sto` &&
             `p``}styleToString(e,t,r=null){let a=``${e} {\r\n``;for(const e in t)e.startsWith("$")||(a+=``  ${e}: ${t[e]};\r\n``);return r&&(a+=r),a+"}\r\n"}numberingCounter(e,t){return``${this.className}-num-${e}` &&
             `-${t}``}levelTextToContent(e,t,r,a){return``"${e.replace(/%\d*/g,e=>{let t=parseInt(e.substring(1),10)-1;return``"counter(${this.numberingCounter(r,t)}, ${a})"``})}${{tab:"\\9",space:"\\a0"}[t]??""}"` &&
             ```}numFormatToCssValue(e){return{none:"none",bullet:"disc",decimal:"decimal",lowerLetter:"lower-alpha",upperLetter:"upper-alpha",lowerRoman:"lower-roman",upperRoman:"upper-roman",decimalZero:"decimal-` &&
             `leading-zero",aiueo:"katakana",aiueoFullWidth:"katakana",chineseCounting:"simp-chinese-informal",chineseCountingThousand:"simp-chinese-informal",chineseLegalSimplified:"simp-chinese-formal",chosung:"h` &&
             `angul-consonant",ideographDigital:"cjk-ideographic",ideographTraditional:"cjk-heavenly-stem",ideographLegalTraditional:"trad-chinese-formal",ideographZodiac:"cjk-earthly-branch",iroha:"katakana-iroha"` &&
             `,irohaFullWidth:"katakana-iroha",japaneseCounting:"japanese-informal",japaneseDigitalTenThousand:"cjk-decimal",japaneseLegal:"japanese-formal",thaiNumbers:"thai",koreanCounting:"korean-hangul-formal",` &&
             `koreanDigital:"korean-hangul-formal",koreanDigital2:"korean-hanja-informal",hebrew1:"hebrew",hebrew2:"hebrew",hindiNumbers:"devanagari",ganada:"hangul",taiwaneseCounting:"cjk-ideographic",taiwaneseCou` &&
             `ntingThousand:"cjk-ideographic",taiwaneseDigital:"cjk-decimal"}[e]??e}refreshTabStops(){this.options.experimental&&setTimeout(()=>{const e=function(e=document.body){const t=document.createElement("div` &&
             `");t.style.width="100pt",e.appendChild(t);const r=100/t.offsetWidth;return e.removeChild(t),r}();for(let t of this.currentTabs)We(t.span,t.stops,this.defaultTabSize,e)},500)}createElementNS(e,t,r,a){r` &&
             `eturn this.h({ns:e,tagName:t,children:a,...r})}createElement(e,t,r){return this.createElementNS(Ge.html,e,t,r)}createMathMLElement(e,t,r){return this.createElementNS(Ge.mathML,e,t,r)}createSvgElement(` &&
             `e,t,r){return this.createElementNS(Ge.svg,e,t,r)}later(e){this.postRenderTasks.push(e)}}const Je={ignoreHeight:!1,ignoreWidth:!1,ignoreFonts:!1,breakPages:!0,debug:!1,experimental:!1,className:"docx",` &&
             `inWrapper:!0,hideWrapperOnPrint:!1,trimXmlDeclaration:!0,ignoreLastRenderedPageBreak:!0,renderHeaders:!0,renderFooters:!0,renderFootnotes:!0,renderEndnotes:!0,useBase64URL:!1,renderChanges:!1,renderCo` &&
             `mments:!1,renderAltChunks:!0,h:Ue};function Ze(e,t){const r={...Je,...t};return ve.load(e,new Oe(r),r)}async function Ye(e,t){const r={...Je,...t},a=new qe;return await a.render(e,r)}e.defaultOptions=` &&
             `Je,e.parseAsync=Ze,e.renderAsync=async function(e,t,r,a){const s=await Ze(e,a),n=await Ye(s,a);r??(r=t),r.innerHTML="",t.innerHTML="";for(let e of n){("STYLE"===e.nodeName?r:t).appendChild(e)}return s` &&
             `},e.renderDocument=Ye});` && |\n|.

  ENDMETHOD.

ENDCLASS.
