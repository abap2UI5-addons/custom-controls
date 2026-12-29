* =====================================================================
* GENERATED FILE - DO NOT EDIT
* lib/diff2html.js - diff2html@3.8.32 tools/diff2html-entry.mjs
* Licence: MIT - the text is in LICENSES-THIRD-PARTY.txt of
* abap2UI5-addons/custom-controls.
* An esbuild bundle of that file and what it imports, as a terser print.
* Served as z2ui5-name=lib/diff2html.js, hash a548ade627c97e43.
*
* The copyright notices and licence texts of what this file carries:
*
* ============================================================================
* diff2html 3.8.32  -  MIT
* https://diff2html.xyz
* ============================================================================
*
* Copyright 2014-2016 Rodrigo Fernandes https://rtfpessoa.github.io/
*
* Permission is hereby granted, free of charge, to any person obtaining a copy of this software and
* associated
* documentation files (the "Software"), to deal in the Software without restriction, including without
* limitation the
* rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the
* Software, and to permit
* persons to whom the Software is furnished to do so, subject to the following conditions:
*
* The above copyright notice and this permission notice shall be included in all copies or substantial
* portions of the
* Software.
*
* THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT
* NOT LIMITED TO THE
* WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT
* SHALL THE AUTHORS OR
* COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF
* CONTRACT, TORT OR
* OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
* THE SOFTWARE.
*
* ============================================================================
* @profoundlogic/hogan 3.0.4  -  Apache-2.0
* https://github.com/ProfoundLogic/hogan.js-ProfoundLogic#readme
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
* ============================================================================
* diff 9.0.0  -  BSD-3-Clause
*
* ============================================================================
*
* BSD 3-Clause License
*
* Copyright (c) 2009-2015, Kevin Decker <kpdecker@gmail.com>
* All rights reserved.
*
* Redistribution and use in source and binary forms, with or without
* modification, are permitted provided that the following conditions are met:
*
* 1. Redistributions of source code must retain the above copyright notice, this
*    list of conditions and the following disclaimer.
*
* 2. Redistributions in binary form must reproduce the above copyright notice,
*    this list of conditions and the following disclaimer in the documentation
*    and/or other materials provided with the distribution.
*
* 3. Neither the name of the copyright holder nor the names of its
*    contributors may be used to endorse or promote products derived from
*    this software without specific prior written permission.
*
* THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
* AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
* IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
* DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
* FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
* DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
* SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
* CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
* OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
* OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
*
* Generated by tools/app2abap.mjs. Change the sources and run
* 'npm run build' to regenerate; CI fails any manual edit here.
* =====================================================================
CLASS /z2ui5/cl_cci_lib_difhtml DEFINITION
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


CLASS /z2ui5/cl_cci_lib_difhtml IMPLEMENTATION.

  METHOD get.

    result = part_01( ).

  ENDMETHOD.

  METHOD part_01.

    result = `/*! diff2html 3.8.32 - MIT` && |\n| &&
             ` * Copyright 2014-2016 Rodrigo Fernandes https://rtfpessoa.github.io/` && |\n| &&
             ` * Copyright (c) 2009-2015, Kevin Decker <kpdecker@gmail.com>` && |\n| &&
             ` * The licence texts: the header of the ABAP class that serves this file, and` && |\n| &&
             ` * LICENSES-THIRD-PARTY.txt of https://github.com/abap2UI5-addons/custom-controls */` && |\n| &&
             `var z2ui5CciDiff2Html=(()=>{var It=Object.create;var qe=Object.defineProperty;var Ot=Object.getOwnPropertyDescriptor;var Mt=Object.getOwnPropertyNames;var Ut=Object.getPrototypeOf,kt=Object.prototype.` &&
             `hasOwnProperty;var un=(t,n)=>()=>{try{return n||t((n={exports:{}}).exports,n),n.exports}catch(i){throw n=0,i}},At=(t,n)=>{for(var i in n)qe(t,i,{get:n[i],enumerable:!0})},Rn=(t,n,i,e)=>{if(n&&typeof n` &&
             `=="object"||typeof n=="function")for(let s of Mt(n))!kt.call(t,s)&&s!==i&&qe(t,s,{get:()=>n[s],enumerable:!(e=Ot(n,s))||e.enumerable});return t};var jn=(t,n,i)=>(i=t!=null?It(Ut(t)):{},Rn(n||!t||!t.__` &&
             `esModule?qe(i,"default",{value:t,enumerable:!0}):i,t)),Bt=t=>Rn(qe({},"__esModule",{value:!0}),t);var wt=un(On=>{(function(t){var n=/\S/,i=/\"/g,e=/\n/g,s=/\r/g,l=/\\/g,r=/\u2028/,f=/\u2029/;t.tags={"` &&
             `#":1,"^":2,"<":3,$:4,"/":5,"!":6,">":7,"=":8,_v:9,"{":10,"&":11,_t:12},t.scan=function(b,w){var F=b.length,R=0,q=1,pe=2,W=R,ge=null,We=null,ie="",z=[],me=!1,k=0,A=0,fe="{{",G="}}";function Ie(){ie.len` &&
             `gth>0&&(z.push({tag:"_t",text:new String(ie)}),ie="")}function Oe(){for(var $=!0,V=A;V<z.length;V++)if($=t.tags[z[V].tag]<t.tags._v||z[V].tag=="_t"&&z[V].text.match(n)===null,!$)return!1;return $}func` &&
             `tion be($,V){if(Ie(),$&&Oe())for(var Y=A,se;Y<z.length;Y++)z[Y].text&&((se=z[Y+1])&&se.tag==">"&&(se.indent=z[Y].text.toString()),z.splice(Y,1));else V||z.push({tag:``\n``});me=!1,A=z.length}function ` &&
             `Me($,V){var Y="="+G,se=$.indexOf(Y,V),de=o($.substring($.indexOf("=",V)+1,se)).split(" ");return fe=de[0],G=de[de.length-1],se+Y.length-1}for(w&&(w=w.split(" "),fe=w[0],G=w[1]),k=0;k<F;k++)W==R?d(fe,b` &&
             `,k)?(--k,Ie(),W=q):b.charAt(k)==``\n``?be(me):ie+=b.charAt(k):W==q?(k+=fe.length-1,We=t.tags[b.charAt(k+1)],ge=We?b.charAt(k+1):"_v",ge=="="?(k=Me(b,k),W=R):(We&&k++,W=pe),me=k):d(G,b,k)?(z.push({tag:` &&
             `ge,n:o(ie),otag:fe,ctag:G,i:ge=="/"?me-fe.length:k+G.length}),ie="",k+=G.length-1,W=R,ge=="{"&&(G=="}}"?k++:a(z[z.length-1]))):ie+=b.charAt(k);return be(me,!0),z};function a(h){h.n.substr(h.n.length-1` &&
             `)==="}"&&(h.n=h.n.substring(0,h.n.length-1))}function o(h){return h.trim?h.trim():h.replace(/^\s*|\s*$/g,"")}function d(h,b,w){if(b.charAt(w)!=h.charAt(0))return!1;for(var F=1,R=h.length;F<R;F++)if(b.` &&
             `charAt(w+F)!=h.charAt(F))return!1;return!0}var p={_t:!0,"\n":!0,$:!0,"/":!0};function c(h,b,w,F){var R=[],q=null,pe=null,W=null;for(pe=w[w.length-1];h.length>0;){if(W=h.shift(),pe&&pe.tag=="<"&&!(W.ta` &&
             `g in p))throw new Error("Illegal content in < super tag.");if(t.tags[W.tag]<=t.tags.$||u(W,F))w.push(W),W.nodes=c(h,W.tag,w,F);else if(W.tag=="/"){if(w.length===0)throw new Error("Closing tag without ` &&
             `opener: /"+W.n);if(q=w.pop(),W.n!=q.n&&!m(W.n,q.n,F))throw new Error("Nesting error: "+q.n+" vs. "+W.n);return q.end=W.i,R}else W.tag==``\n``&&(W.last=h.length==0||h[0].tag==``\n``);R.push(W)}if(w.len` &&
             `gth>0)throw new Error("missing closing tag: "+w.pop().n);return R}function u(h,b){for(var w=0,F=b.length;w<F;w++)if(b[w].o==h.n)return h.tag="#",!0}function m(h,b,w){for(var F=0,R=w.length;F<R;F++)if(` &&
             `w[F].c==h&&w[F].o==b)return!0}function g(h){var b=[];for(var w in h)b.push('"'+v(w)+'": function(c,p,t,i) {'+h[w]+"}");return"{ "+b.join(",")+" }"}function x(h){var b=[];for(var w in h.partials)b.push` &&
             `('"'+v(w)+'":{name:"'+v(h.partials[w].name)+'", '+x(h.partials[w])+"}");return"partials: {"+b.join(",")+"}, subs: "+g(h.subs)}t.stringify=function(h,b,w){return"{code: function (c,p,i) { "+t.wrapMain(` &&
             `h.code)+" },"+x(h)+"}"};var D=0;t.generate=function(h,b,w){D=0;var F={code:"",subs:{},partials:{}};return t.walk(h,F),w.asString?this.stringify(F,b,w):this.makeTemplate(F,b,w)},t.wrapMain=function(h){` &&
             `return'var t=this;t.b(i=i||"");'+h+"return t.fl();"},t.template=t.Template,t.makeTemplate=function(h,b,w){var F=this.makePartials(h);return F.code=new Function("c","p","i",this.wrapMain(h.code)),new t` &&
             `his.template(F,b,this,w)},t.makePartials=function(h){var b,w={subs:{},partials:h.partials,name:h.name};for(b in w.partials)w.partials[b]=this.makePartials(w.partials[b]);for(b in h.subs)w.subs[b]=new ` &&
             `Function("c","p","t","i",h.subs[b]);return w};function v(h){return h.replace(l,"\\\\").replace(i,'\\"').replace(e,"\\n").replace(s,"\\r").replace(r,"\\u2028").replace(f,"\\u2029")}function N(h){return` &&
             `~h.indexOf(".")?"d":"f"}function L(h,b){var w="<"+(b.prefix||""),F=w+h.n+D++;return b.partials[F]={name:h.n,partials:{}},b.code+='t.b(t.rp("'+v(F)+'",c,p,"'+(h.indent||"")+'"));',F}t.codegen={"#":func` &&
             `tion(h,b){b.code+="if(t.s(t."+N(h.n)+'("'+v(h.n)+'",c,p,1),c,p,0,'+h.i+","+h.end+',"'+h.otag+" "+h.ctag+'")){t.rs(c,p,function(c,p,t){',t.walk(h.nodes,b),b.code+="});c.pop();}"},"^":function(h,b){b.co` &&
             `de+="if(!t.s(t."+N(h.n)+'("'+v(h.n)+'",c,p,1),c,p,1,0,0,"")){',t.walk(h.nodes,b),b.code+="};"},">":L,"<":function(h,b){var w={partials:{},code:"",subs:{},inPartial:!0};t.walk(h.nodes,w);var F=b.partia` &&
             `ls[L(h,b)];F.subs=w.subs,F.partials=w.partials},$:function(h,b){var w={subs:{},code:"",partials:b.partials,prefix:h.n};t.walk(h.nodes,w),b.subs[h.n]=w.code,b.inPartial||(b.code+='t.sub("'+v(h.n)+'",c,` &&
             `p,i);')},"\n":function(h,b){b.code+=Z('"\\n"'+(h.last?"":" + i"))},_v:function(h,b){b.code+="t.b(t.v(t."+N(h.n)+'("'+v(h.n)+'",c,p,0)));'},_t:function(h,b){b.code+=Z('"'+v(h.text)+'"')},"{":H,"&":H};f` &&
             `unction H(h,b){b.code+="t.b(t.t(t."+N(h.n)+'("'+v(h.n)+'",c,p,0)));'}function Z(h){return"t.b("+h+");"}t.walk=function(h,b){for(var w,F=0,R=h.length;F<R;F++)w=t.codegen[h[F].tag],w&&w(h[F],b);return b` &&
             `},t.parse=function(h,b,w){return w=w||{},c(h,"",[],w.sectionTags||[])},t.cache={},t.cacheKey=function(h,b){return[h,!!b.asString,!!b.disableLambda,b.delimiters,!!b.modelGet].join("||")},t.compile=func` &&
             `tion(h,b){b=b||{};var w=t.cacheKey(h,b),F=this.cache[w];if(F){var R=F.partials;for(var q in R)delete R[q].instance;return F}return F=this.generate(this.parse(this.scan(h,b.delimiters),h,b),h,b),this.c` &&
             `ache[w]=F}})(typeof On<"u"?On:Hogan)});var xt=un(Mn=>{var Mi={};(function(t){t.Template=function(c,u,m,g){c=c||{},this.r=c.code||this.r,this.c=m,this.options=g||{},this.text=u||"",this.partials=c.part` &&
             `ials||{},this.subs=c.subs||{},this.buf=""},t.Template.prototype={r:function(c,u,m){return""},v:d,t:o,render:function(u,m,g){return this.ri([u],m||{},g)},ri:function(c,u,m){return this.r(c,u,m)},ep:fun` &&
             `ction(c,u){var m=this.partials[c],g=u[m.name];if(m.instance&&m.base==g)return m.instance;if(typeof g=="string"){if(!this.c)throw new Error("No compiler available.");g=this.c.compile(g,this.options)}if` &&
             `(!g)return null;if(this.partials[c].base=g,m.subs){u.stackText||(u.stackText={});for(key in m.subs)u.stackText[key]||(u.stackText[key]=this.activeSub!==void 0&&u.stackText[this.activeSub]?u.stackText[` &&
             `this.activeSub]:this.text);g=i(g,m.subs,m.partials,this.stackSubs,this.stackPartials,u.stackText)}return this.partials[c].instance=g,g},rp:function(c,u,m,g){var x=this.ep(c,m);return x?x.ri(u,m,g):""}` &&
             `,rs:function(c,u,m){var g=c[c.length-1];if(!p(g)){m(c,u,this);return}for(var x=0;x<g.length;x++)c.push(g[x]),m(c,u,this),c.pop()},s:function(c,u,m,g,x,D,v){var N;return p(c)&&c.length===0?!1:(typeof c` &&
             `=="function"&&(c=this.ms(c,u,m,g,x,D,v)),N=!!c,!g&&N&&u&&u.push(typeof c=="object"?c:u[u.length-1]),N)},d:function(c,u,m,g){var x,D=c.split("."),v=this.f(D[0],u,m,g),N=this.options.modelGet,L=null;if(` &&
             `c==="."&&p(u[u.length-2]))v=u[u.length-1];else for(var H=1;H<D.length;H++)x=n(D[H],v,N),x!==void 0?(L=v,v=x):v="";return g&&!v?!1:(!g&&typeof v=="function"&&(u.push(L),v=this.mv(v,u,m),u.pop()),v)},f:` &&
             `function(c,u,m,g){for(var x=!1,D=null,v=!1,N=this.options.modelGet,L=u.length-1;L>=0;L--)if(D=u[L],x=n(c,D,N),x!==void 0){v=!0;break}return v?(!g&&typeof x=="function"&&(x=this.mv(x,u,m)),x):g?!1:""},` &&
             `ls:function(c,u,m,g,x,D){var v=this.options.delimiters;return this.options.delimiters=D,this.b(this.ct(o(c.call(u,x,m)),u,g)),this.options.delimiters=v,!1},ct:function(c,u,m){if(this.options.disableLa` &&
             `mbda)throw new Error("Lambda features disabled.");return this.c.compile(c,this.options).render(u,m)},b:function(c){this.buf+=c},fl:function(){var c=this.buf;return this.buf="",c},ms:function(c,u,m,g,x` &&
             `,D,v){var N,L=u[u.length-1],H=c.call(L);return typeof H=="function"?g?!0:(N=this.activeSub&&this.subsText&&this.subsText[this.activeSub]?this.subsText[this.activeSub]:this.text,this.ls(H,L,u,m,N.subst` &&
             `ring(x,D),v)):H},mv:function(c,u,m){var g=u[u.length-1],x=c.call(g);return typeof x=="function"?this.ct(o(x.call(g)),g,m):x},sub:function(c,u,m,g){var x=this.subs[c];x&&(this.activeSub=c,x(u,m,this,g)` &&
             `,this.activeSub=!1)}};function n(c,u,m){var g;return u&&typeof u=="object"&&(u[c]!==void 0?g=u[c]:m&&u.get&&typeof u.get=="function"&&(g=u.get(c))),g}function i(c,u,m,g,x,D){function v(){}v.prototype=` &&
             `c;function N(){}N.prototype=c.subs;var L,H=new v;H.subs=new N,H.subsText={},H.buf="",g=g||{},H.stackSubs=g,H.subsText=D;for(L in u)g[L]||(g[L]=u[L]);for(L in g)H.subs[L]=g[L];x=x||{},H.stackPartials=x` &&
             `;for(L in m)x[L]||(x[L]=m[L]);for(L in x)H.partials[L]=x[L];return H}var e=/&/g,s=/</g,l=/>/g,r=/\'/g,f=/\"/g,a=/[&<>\"\']/;function o(c){return String(c??"")}function d(c){return c=o(c),a.test(c)?c.r` &&
             `eplace(e,"&amp;").replace(s,"&lt;").replace(l,"&gt;").replace(r,"&#39;").replace(f,"&quot;"):c}var p=Array.isArray||function(c){return Object.prototype.toString.call(c)==="[object Array]"}})(typeof Mn` &&
             `<"u"?Mn:Mi)});var Un=un((Ns,yt)=>{var dn=wt();dn.Template=xt().Template;dn.template=dn.Template;yt.exports=dn});var Ri={};At(Ri,{createTwoFilesPatch:()=>Fn,html:()=>Et,parse:()=>Tt});var Rt=/^"(?:[^"\` &&
             `\]|\\.)*"/,$n=/^"(?:[^"\\]|\\.)*"$/,Xn=/[\n\r\u2028\u2029]/;function Je(t,n,i,{prefixed:e,devNull:s}){return s&&i-n===9&&t.startsWith("/dev/null",n)?!0:e?i-n>2&&"abciow".includes(t[n])&&t[n+1]==="/":i` &&
             `>n}function jt(t,n){return $n.test(t)||!t.includes('"')&&Je(t,0,t.length,n)}function Ye(t,n,i){var e;if(t.startsWith('"')){let l=(e=Rt.exec(t))===null||e===void 0?void 0:e[0];if(l===void 0||!t.startsW` &&
             `ith(n,l.length))return null;let r=t.slice(l.length+n.length);return jt(r,i)?[l,r]:null}let s=t.indexOf('"');if(s!==-1){let l=s-n.length;if(l<0||!t.startsWith(n,l))return null;let r=t.slice(s);return J` &&
             `e(t,0,l,i)&&$n.test(r)?[t.slice(0,l),r]:null}for(let l=t.lastIndexOf(n);l!==-1;l=l>0?t.lastIndexOf(n,l-1):-1)if(Je(t,l+n.length,t.length,i)&&Je(t,0,l,i))return[t.slice(0,l),t.slice(l+n.length)];return` &&
             ` null}function qn(t,n={}){let i="diff --git ";if(!t.startsWith(i))return null;let e=t.slice(i.length),s=e.includes('"')?null:Yn(e," ",n);return s??Ye(e," ",{prefixed:!0})}function hn(t){let n="Binary ` &&
             `files ",i=" differ";return t.startsWith(n)&&t.endsWith(i)&&t.length>=n.length+i.length?t.slice(n.length,t.length-i.length):null}var ce=" and ",Ne="/dev/null",zn=2;function Jn(t,n){let i=hn(t);return i` &&
             `===null?null:Ye(i,ce,{prefixed:n})}function zt(t,n){return"abciow".includes(t[n])&&t[n+1]==="/"}function _n(t){return t?[t,null,""]:[null,""]}function Gn(t,n,i){return i===null?zt(t,n):t.startsWith(i,` &&
             `n)}function _t(t,n,i,e){var s,l;let r=(s=i?.length)!==null&&s!==void 0?s:zn,f=(l=e?.length)!==null&&l!==void 0?l:zn,a=(t.length-n.length-r-f)/2;if(!Number.isInteger(a)||a<=0)return null;let o=r+a,d=o+` &&
             `n.length;return!Gn(t,0,i)||!t.startsWith(n,o)||!Gn(t,d,e)||t.slice(r,o)!==t.slice(d+f)?null:[t.slice(0,o),t.slice(d)]}function Yn(t,n,{srcPrefix:i,dstPrefix:e}){for(let s of _n(i))for(let l of _n(e)){` &&
             `let r=_t(t,n,s,l);if(r!==null)return r}return null}function Gt(t,n){return t.startsWith(Ne+ce)?[Ne,t.slice(Ne.length+ce.length)]:t.endsWith(ce+Ne)?[t.slice(0,-(ce.length+Ne.length)),Ne]:Yn(t,ce,n)}fun` &&
             `ction Qn(t,n){var i;let e=hn(t);if(e===null)return null;let s=e.includes('"')?null:Gt(e,n);return(i=s??Ye(e,ce,{prefixed:!0,devNull:!0}))!==null&&i!==void 0?i:Ye(e,ce,{prefixed:!1,devNull:!0})}functio` &&
             `n Vt(t){let n=new Array(t.length).fill(0),i=0,e=0;for(let s=1;s<t.length;s++){for(s<e&&(n[s]=Math.min(e-s,n[s-i]));s+n[s]<t.length&&t[n[s]]===t[s+n[s]];)n[s]++;s+n[s]>e&&(i=s,e=s+n[s])}return n}functi` &&
             `on Zn(t){let n=hn(t);if(n===null||n.length===0||Xn.test(n))return null;let i=" and ",e=Vt(n.split("").reverse().join("")),s=null,l=-1;for(let r=n.indexOf(i);r!==-1;r=n.indexOf(i,r+1)){let f=n.length-r` &&
             `-i.length,a=r===0?0:e[n.length-r],o=Math.min(a,r,f);o>=l&&(s=[n.slice(0,r),n.slice(r+i.length)],l=o)}return s}var Vn=/\s\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}(?:\.\d+)? [+-]\d{4}/g,$t=/\s/;function Kn(t)` &&
             `{let n=-1;for(let s=t.length-1;s>=0;s--)if(Xn.test(t[s])){n=s;break}Vn.lastIndex=Math.max(0,n);let i=Vn.exec(t);if(i===null)return t;let e=i.index;for(;e>0&&$t.test(t[e-1]);)e--;return t.slice(0,e)}va` &&
             `r O;(function(t){t.INSERT="insert",t.DELETE="delete",t.CONTEXT="context"})(O||(O={}));var et={LINE_BY_LINE:"line-by-line",SIDE_BY_SIDE:"side-by-side"},nt={LINES:"lines",WORDS:"words",NONE:"none"},tt={` &&
             `WORD:"word",CHAR:"char"},ve;(function(t){t.AUTO="auto",t.DARK="dark",t.LIGHT="light"})(ve||(ve={}));function Qe(t,n){let e=t.slice(Math.max(t.lastIndexOf("/"),t.lastIndexOf("\\"))+1).split(".");return` &&
             ` e.length>1?e[e.length-1]:n}function Xt(t,n){return n.reduce((i,e)=>i||t.startsWith(e),!1)}var it=t=>t.startsWith("diff --git")||t.startsWith("diff --combined")||t.startsWith("diff --cc"),st=/^From (?` &&
             `:[0-9a-f]{40}|[0-9a-f]{64}) Mon Sep 17 00:00:00 2001$/,at=13;function qt(t){var n;let i=(n=/\r\n|\r|\n/.exec(t))===null||n===void 0?void 0:n[0];if(i==="\r"){let d=t.split(/\r\n?|\n/);return{rawLines:d` &&
             `,diffLines:d,isLineRest:Jt(t,d)}}let e=t.split(``\n``);if(!t.includes("\r"))return{rawLines:e,diffLines:e,isLineRest:[]};let s=i===``\r\n``?1:0,l=e.length-1,r=e.map((d,p)=>p<l?Yt(d):d.length),f=(d,p)=` &&
             `>Math.max(r[p],d.length-s);if(e.some((d,p)=>Qt(d,r[p]))){let d={rawLines:[],diffLines:[],isLineRest:[]};return e.forEach((p,c)=>Zt(p,r[c],f(p,c),d)),d}let a=e.map((d,p)=>rt(d,r[p]));return{rawLines:e.` &&
             `map((d,p)=>{let c=f(d,p);return c===r[p]?a[p]:rt(d,c)}),diffLines:a,isLineRest:[]}}function Jt(t,n){if(!t.includes(``\n``))return[];let i=0;return n.map(e=>{let s=i>0&&t.charCodeAt(i-1)===at,l=i+e.len` &&
             `gth;return i=l+(t.startsWith(``\r\n``,l)?2:1),s})}function Yt(t){let n=t.length;for(;n>0&&t.charCodeAt(n-1)===at;)n--;return n}function Qt(t,n){let i=t.indexOf("\r");return i!==-1&&i<n}function rt(t,n`.
    result = result &&
             `){return n===t.length?t:t.slice(0,n)}function Zt(t,n,i,e){let s=0;for(let l=t.indexOf("\r");l!==-1&&l<n;l=t.indexOf("\r",l+1)){let r=t.slice(s,l);e.rawLines.push(r),e.diffLines.push(r),e.isLineRest.pu` &&
             `sh(s>0),s=l+1}e.rawLines.push(t.slice(s,i)),e.diffLines.push(t.slice(s,n)),e.isLineRest.push(s>0)}var Kt={a:"\x07",b:"\b",t:"\t",n:``\n``,v:"\v",f:"\f",r:"\r",'"':'"',"\\":"\\"};function ft(t){return ` &&
             `t.length>=2&&t.startsWith('"')&&t.endsWith('"')}function le(t){return ft(t)?t.slice(1,-1).replace(/(?:\\[0-3][0-7]{2})+|\\([abtnvfr"\\])/g,(n,i)=>{if(i!==void 0)return Kt[i];let e=n.replace(/\\([0-3][` &&
             `0-7]{2})/g,(s,l)=>``%${parseInt(l,8).toString(16).padStart(2,"0")}``);try{return decodeURIComponent(e)}catch{return n}}):t}var lt=["a/","b/","i/","w/","c/","o/"];function re(t,n,i){let e=le(t);if(e===` &&
             `i)return e;let s=n&&n!==e?[...lt,n]:lt,l=Math.max(0,...s.filter(r=>e.startsWith(r)).map(r=>r.length));return e.slice(l)}function ot(t,n,i,e){let s=t.slice(4);if(s.endsWith("\t"))s=s.slice(0,-1);else i` &&
             `f(!n&&!ft(s)){let l=s.indexOf("\t");l!==-1&&(s=s.slice(0,l)),s=Kn(s)}return re(s,i,e)}function ei([t,n],{srcPrefix:i,dstPrefix:e}){if(typeof i=="string"&&typeof e=="string"){let s=le(t),l=s.slice(i.le` &&
             `ngth);if(s===i+l&&le(n)===e+l)return l}return t===n?le(t):null}function pn(t,n={}){let i=[],e=null,s=null,l=null,r=null,f=1,a=null,o=null,d=!1,p=!1,c=null,u=null,m=null,g=null,x="--- ",D="+++ ",v="@@"` &&
             `,N=/^old mode (\d{6})/,L=/^new mode (\d{6})/,H=/^deleted file mode (\d{6})/,Z=/^new file mode (\d{6})/,h=/^copy from (.+)/,b=/^copy to (.+)/,w=/^rename from (.+)/,F=/^rename to (.+)/,R=/^similarity in` &&
             `dex (\d+)%/,q=/^dissimilarity index (\d+)%/,pe=/^index ([\da-z]+)\.\.([\da-z]+)\s*(\d{6})?/,W=/^GIT binary patch/,ge=/^diff --(?:cc|combined) (.+)/,We=/^index ([\da-z]+(?:,[\da-z]+){1,99})\.\.([\da-z]` &&
             `+)/,ie=/^mode (\d{6}(?:,\d{6}){1,99})\.\.(\d{6})/,z=/^new file mode (\d{6})/,me=/^deleted file mode (\d{6}),(\d{6})/,{rawLines:k,diffLines:A,isLineRest:fe}=qt(t),G=E=>{var C;return(C=A[E])!==null&&C!=` &&
             `=void 0?C:""},Ie=st.test(A[0]),Oe=!1;function be(){s!==null&&e!==null&&(e.blocks.push(s),s=null)}function Me(){var E;e!==null&&(!e.oldName&&c!==null&&(e.oldName=c),!e.newName&&u!==null&&(e.newName=u),` &&
             `e.newName&&(e.language||(e.language=Qe(e.newName,Qe((E=e.oldName)!==null&&E!==void 0?E:"",e.language))),i.push(e),e=null)),c=null,u=null}function $(){be(),Me(),p=!1,m=null,g=null,e={blocks:[],deletedL` &&
             `ines:0,addedLines:0}}function V(E){be(),d=!1;let C,Q=null;if(e!==null)if(a=null,o=null,f=1,C=/^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@.*/.exec(E))e.isCombined=!1,l=parseInt(C[1],10),r=parseInt(C[3]` &&
             `,10),a=C[2]===void 0?1:parseInt(C[2],10),o=C[4]===void 0?1:parseInt(C[4],10);else if(C=/^(@@@+)((?: -\d+(?:,\d+)?){2,100}) \+(\d+)(?:,(\d+))? \1/.exec(E)){let J=C[2].trim().split(" ");f=J.length,e.isC` &&
             `ombined=!0,e.parentCount=J.length,l=parseInt(J[0].slice(1),10),Q=parseInt(J[1].slice(1),10),r=parseInt(C[3],10),o=C[4]===void 0?1:parseInt(C[4],10)}else E.startsWith(v)&&console.error("Failed to parse` &&
             ` lines, starting in 0!"),l=0,r=0,e.isCombined=!1;s={lines:[],oldStartLine:l,oldStartLine2:Q,newStartLine:r,header:E}}function Y(E){if(e===null||s===null||l===null||r===null)return;let C={content:E},Q=` &&
             `E.slice(0,f),J=Q.includes("+"),S=!J&&Q.includes("-");a!==null&&!J&&a--,o!==null&&!S&&o--;let y=(J?E.startsWith(" "):!S||E.startsWith("-"))?l++:void 0;J?(e.addedLines++,C.type=O.INSERT,C.oldNumber=void` &&
             ` 0,C.newNumber=r++):S?(e.deletedLines++,C.type=O.DELETE,C.oldNumber=y,C.newNumber=void 0):(C.type=O.CONTEXT,C.oldNumber=y,C.newNumber=r++),s.lines.push(C)}function se(E){E.isTooBig=!0,E.addedLines=0,E` &&
             `.deletedLines=0,E.blocks=[],s=null;let C=typeof n.diffTooBigMessage=="function"?n.diffTooBigMessage(i.length,E):"Diff too big to be displayed";V(C)}let de={from:-1,until:-1,found:!1};function Ve(E){if` &&
             `(E>=de.from&&E<de.until)return de.found;let C=E+1,Q=!1;for(;C<A.length-3&&!it(A[C]);){if(A[C].startsWith(x)&&A[C+1].startsWith(D)&&A[C+2].startsWith(v)){Q=!0;break}C++}return de={from:E,until:C,found:` &&
             `Q},Q}function $e(E="Binary file"){V(E),d=!0}function Ft(){return o!==null&&o<=0&&(a===null||a<=0)}function Ht(E){return p&&s===null&&A[E]!=="--- /dev/null"&&G(E+1).startsWith(x)}let Ce=0;function Dt(E` &&
             `){if(o===null||o<=0||a===0)return!1;if(Ce<=E)for(Ce=E+1;A[Ce]==="";)Ce++;let C=Math.min(Ce,A.length-1)-E;return(a===null||a===o)&&C>=o||Pt(Ce)}function Pt(E){return E>=A.length||!Xt(A[E],[" ","+","-",` &&
             `"\\ "])?!1:!(!e?.isGitDiff&&E+2<A.length&&A[E].startsWith(x)&&A[E+1].startsWith(D)&&A[E+2].startsWith(v))}let An=-1;return A.forEach((E,C)=>{let J=!E&&s!==null&&Dt(C)?" ".repeat(f):"",S=J||E;if(Ie&&st` &&
             `.test(S)){be(),Me(),Oe=!1;return}if(Oe)return;if(Ie&&S==="-- "&&e?.isGitDiff&&(!s||a===0&&o===0)){Oe=!0;return}if(S.startsWith("\\ ")){let Xe=s?.lines,Bn=Xe?.[Xe.length-1];Bn&&An===C-1&&(Bn.noNewline=` &&
             `S);return}if(!S)return;let cn=S.startsWith("+")||S.startsWith("-")||S.startsWith(" ");if(s&&!cn&&S!=="~"&&!fe[C]&&(e?.isTooBig||Ft())&&(d=!0),S.startsWith("*"))return;let y;if(it(S)){if($(),(y=qn(S,n)` &&
             `)?(m=g=ei(y,n),c=re(y[0],n.srcPrefix,m),u=re(y[1],n.dstPrefix,g)):(y=ge.exec(S))&&(m=g=le(y[1]),c=u=m),e===null)throw new Error("Where is my file !!!");e.isGitDiff=!0,p=!S.startsWith("diff --git");ret` &&
             `urn}if(S.startsWith("Binary files")&&!e?.isGitDiff){if($(),((y=Jn(S,!0))||(y=Zn(S)))&&(c=re(y[0],n.srcPrefix),u=re(y[1],n.dstPrefix)),e===null)throw new Error("Where is my file !!!");e.isBinary=!0,$e(` &&
             `);return}if((!e||!e.isGitDiff&&e&&S.startsWith(x)&&G(C+1).startsWith(D)&&(!s||d||G(C+2).startsWith(v)))&&$(),p&&e?.newName&&!s&&!S.startsWith("@@@"))return;let Wt=s!==null&&d&&!S.startsWith(v);if(e?.i` &&
             `sTooBig){S.startsWith(v)&&(d=!1);return}if(e&&typeof n.diffMaxLineLength=="number"&&S.length>n.diffMaxLineLength&&(S.startsWith(v)||s!==null&&!d)){se(e);return}if(!Wt){if(S.startsWith(x)&&(G(C+1).star` &&
             `tsWith(D)||Ht(C))||S.startsWith(D)&&G(C-1).startsWith(x)){if(e&&!e.oldName&&S.startsWith("--- ")&&(y=ot(S,e.isGitDiff,n.srcPrefix,m))){e.oldName=y,e.language=Qe(e.oldName,e.language);return}if(e&&!e.n` &&
             `ewName&&S.startsWith("+++ ")&&(y=ot(S,e.isGitDiff,n.dstPrefix,g))){e.newName=y,e.language=Qe(e.newName,e.language);return}}if(e&&(S.startsWith(v)||e.isGitDiff&&e.oldName&&e.newName&&!s&&!e.isRename&&!` &&
             `e.isCopy)){V(S);return}if(s&&cn){Y(J+k[C]),An=C,e&&typeof n.diffMaxChanges=="number"&&e.addedLines+e.deletedLines>n.diffMaxChanges&&se(e);return}if(e===null)throw new Error("Where is my file !!!");(y=` &&
             `N.exec(S))?e.oldMode=y[1]:(y=L.exec(S))?e.newMode=y[1]:(y=H.exec(S))?(e.deletedFileMode=y[1],e.isDeleted=!0):(y=Z.exec(S))?(e.newFileMode=y[1],e.isNew=!0):(y=h.exec(S))?(m=le(y[1]),Ve(C)||(e.oldName=m` &&
             `),e.isCopy=!0):(y=b.exec(S))?(g=le(y[1]),Ve(C)||(e.newName=g),e.isCopy=!0):(y=w.exec(S))?(m=le(y[1]),Ve(C)||(e.oldName=m),e.isRename=!0):(y=F.exec(S))?(g=le(y[1]),Ve(C)||(e.newName=g),e.isRename=!0):(` &&
             `y=Qn(S,n))?(e.isBinary=!0,(e.isRename||e.isCopy)&&e.oldName&&e.newName||(e.oldName=re(y[0],n.srcPrefix,m),e.newName=re(y[1],n.dstPrefix,g)),$e()):S==="Binary files differ"?(e.isBinary=!0,$e()):W.test(` &&
             `S)?(e.isBinary=!0,$e(S)):(y=R.exec(S))?e.unchangedPercentage=parseInt(y[1],10):(y=q.exec(S))?e.changedPercentage=parseInt(y[1],10):(y=pe.exec(S))?(e.checksumBefore=y[1],e.checksumAfter=y[2],y[3]&&(e.m` &&
             `ode=y[3])):(y=We.exec(S))?(e.checksumBefore=y[1].split(","),e.checksumAfter=y[2]):(y=ie.exec(S))?(e.oldMode=y[1].split(","),e.newMode=y[2]):(y=z.exec(S))?(e.newFileMode=y[1],e.isNew=!0):(y=me.exec(S))` &&
             `&&(e.deletedFileMode=y[1],e.isDeleted=!0)}}),be(),Me(),i}var K=class{diff(n,i,e={}){let s;typeof e=="function"?(s=e,e={}):"callback"in e&&(s=e.callback);let l=this.castInput(n,e),r=this.castInput(i,e)` &&
             `,f=this.removeEmpty(this.tokenize(l,e)),a=this.removeEmpty(this.tokenize(r,e));return this.diffWithOptionsObj(f,a,e,s)}diffWithOptionsObj(n,i,e,s){var l;let r=v=>{if(v=this.postProcess(v,e),s){setTime` &&
             `out(function(){s(v)},0);return}else return v},f=i.length,a=n.length,o=1,d=f+a;e.maxEditLength!=null&&(d=Math.min(d,e.maxEditLength));let p=(l=e.timeout)!==null&&l!==void 0?l:1/0,c=Date.now()+p,u=[{old` &&
             `Pos:-1,lastComponent:void 0}],m=this.extractCommon(u[0],i,n,0,e);if(u[0].oldPos+1>=a&&m+1>=f)return r(this.buildValues(u[0].lastComponent,i,n));let g=-1/0,x=1/0,D=()=>{for(let v=Math.max(g,-o);v<=Math` &&
             `.min(x,o);v+=2){let N,L=u[v-1],H=u[v+1];L&&(u[v-1]=void 0);let Z=!1;if(H){let b=H.oldPos-v;Z=H&&0<=b&&b<f}let h=L&&L.oldPos+1<a;if(!Z&&!h){u[v]=void 0;continue}if(!h||Z&&L.oldPos<H.oldPos?N=this.addTo` &&
             `Path(H,!0,!1,0,e):N=this.addToPath(L,!1,!0,1,e),m=this.extractCommon(N,i,n,v,e),N.oldPos+1>=a&&m+1>=f)return r(this.buildValues(N.lastComponent,i,n))||!0;u[v]=N,N.oldPos+1>=a&&(x=Math.min(x,v-1)),m+1>` &&
             `=f&&(g=Math.max(g,v+1))}o++};if(s)(function v(){setTimeout(function(){if(o>d||Date.now()>c)return s(void 0);D()||v()},0)})();else for(;o<=d&&Date.now()<=c;){let v=D();if(v)return v}}addToPath(n,i,e,s,` &&
             `l){let r=n.lastComponent;return r&&!l.oneChangePerToken&&r.added===i&&r.removed===e?{oldPos:n.oldPos+s,lastComponent:{count:r.count+1,added:i,removed:e,previousComponent:r.previousComponent}}:{oldPos:` &&
             `n.oldPos+s,lastComponent:{count:1,added:i,removed:e,previousComponent:r}}}extractCommon(n,i,e,s,l){let r=i.length,f=e.length,a=n.oldPos,o=a-s,d=0;for(;o+1<r&&a+1<f&&this.equals(e[a+1],i[o+1],l);)o++,a` &&
             `++,d++,l.oneChangePerToken&&(n.lastComponent={count:1,previousComponent:n.lastComponent,added:!1,removed:!1});return d&&!l.oneChangePerToken&&(n.lastComponent={count:d,previousComponent:n.lastComponen` &&
             `t,added:!1,removed:!1}),n.oldPos=a,o}equals(n,i,e){return e.comparator?e.comparator(n,i):n===i||!!e.ignoreCase&&n.toLowerCase()===i.toLowerCase()}removeEmpty(n){let i=[];for(let e=0;e<n.length;e++)n[e` &&
             `]&&i.push(n[e]);return i}castInput(n,i){return n}tokenize(n,i){return Array.from(n)}join(n){return n.join("")}postProcess(n,i){return n}get useLongestToken(){return!1}buildValues(n,i,e){let s=[],l;for` &&
             `(;n;)s.push(n),l=n.previousComponent,delete n.previousComponent,n=l;s.reverse();let r=s.length,f=0,a=0,o=0;for(;f<r;f++){let d=s[f];if(d.removed)d.value=this.join(e.slice(o,o+d.count)),o+=d.count;else` &&
             `{if(!d.added&&this.useLongestToken){let p=i.slice(a,a+d.count);p=p.map(function(c,u){let m=e[o+u];return m.length>c.length?m:c}),d.value=this.join(p)}else d.value=this.join(i.slice(a,a+d.count));a+=d.` &&
             `count,d.added||(o+=d.count)}}return s}};var gn=class extends K{},dt=new gn;function mn(t,n,i){return dt.diff(t,n,i)}function bn(t,n){let i;for(i=0;i<t.length&&i<n.length;i++)if(t[i]!=n[i])return t.sli` &&
             `ce(0,i);return t.slice(0,i)}function vn(t,n){let i;if(!t||!n||t[t.length-1]!=n[n.length-1])return"";for(i=0;i<t.length&&i<n.length;i++)if(t[t.length-(i+1)]!=n[n.length-(i+1)])return t.slice(-i);return` &&
             ` t.slice(-i)}function Ze(t,n,i){if(t.slice(0,n.length)!=n)throw Error(``string ${JSON.stringify(t)} doesn't start with prefix ${JSON.stringify(n)}; this is a bug``);return i+t.slice(n.length)}function` &&
             ` Ke(t,n,i){if(!n)return t+i;if(t.slice(-n.length)!=n)throw Error(``string ${JSON.stringify(t)} doesn't end with suffix ${JSON.stringify(n)}; this is a bug``);return t.slice(0,-n.length)+i}function Se(` &&
             `t,n){return Ze(t,n,"")}function Ue(t,n){return Ke(t,n,"")}function wn(t,n){return n.slice(0,ti(t,n))}function ti(t,n){let i=0;t.length>n.length&&(i=t.length-n.length);let e=n.length;t.length<n.length&` &&
             `&(e=t.length);let s=Array(e),l=0;s[0]=0;for(let r=1;r<e;r++){for(n[r]==n[l]?s[r]=s[l]:s[r]=l;l>0&&n[r]!=n[l];)l=s[l];n[r]==n[l]&&l++}l=0;for(let r=i;r<t.length;r++){for(;l>0&&t[r]!=n[l];)l=s[l];t[r]==` &&
             `n[l]&&l++}return l}function xn(t,n){let i=[];for(let e of Array.from(n.segment(t))){let s=e.segment;i.length&&/\s/.test(i[i.length-1])&&/\s/.test(s)?i[i.length-1]+=s:i.push(s)}return i}function en(t,n` &&
             `){if(n)return Le(t,n)[1];let i;for(i=t.length-1;i>=0&&t[i].match(/\s/);i--);return t.substring(i+1)}function we(t,n){if(n)return Le(t,n)[0];let i=t.match(/^\s*/);return i?i[0]:""}function Le(t,n){if(!` &&
             `n)return[we(t),en(t)];if(n.resolvedOptions().granularity!="word")throw new Error('The segmenter passed must have a granularity of "word"');let i=xn(t,n),e=i[0],s=i[i.length-1],l=/\s/.test(e)?e:"",r=/\` &&
             `s/.test(s)?s:"";return[l,r]}var nn="a-zA-Z0-9_\\u{AD}\\u{C0}-\\u{D6}\\u{D8}-\\u{F6}\\u{F8}-\\u{2C6}\\u{2C8}-\\u{2D7}\\u{2DE}-\\u{2FF}\\u{1E00}-\\u{1EFF}",ii=new RegExp(``[${nn}]+|\\s+|[^${nn}]``,"ug")` &&
             `,yn=class extends K{equals(n,i,e){return e.ignoreCase&&(n=n.toLowerCase(),i=i.toLowerCase()),n.trim()===i.trim()}tokenize(n,i={}){let e;if(i.intlSegmenter){let r=i.intlSegmenter;if(r.resolvedOptions()` &&
             `.granularity!="word")throw new Error('The segmenter passed must have a granularity of "word"');e=xn(n,r)}else e=n.match(ii)||[];let s=[],l=null;return e.forEach(r=>{/\s/.test(r)?l==null?s.push(r):s.pu` &&
             `sh(s.pop()+r):l!=null&&/\s/.test(l)?s[s.length-1]==l?s.push(s.pop()+r):s.push(l+r):s.push(r),l=r}),s}join(n){return n.map((i,e)=>e==0?i:i.replace(/^\s+/,"")).join("")}postProcess(n,i){if(!n||i.oneChan` &&
             `gePerToken)return n;let e=null,s=null,l=null;return n.forEach(r=>{r.added?s=r:r.removed?l=r:((s||l)&&ct(e,l,s,r,i.intlSegmenter),e=r,s=null,l=null)}),(s||l)&&ct(e,l,s,null,i.intlSegmenter),n}},si=new ` &&
             `yn;function ct(t,n,i,e,s){if(n&&i){let[l,r]=Le(n.value,s),[f,a]=Le(i.value,s);if(t){let o=bn(l,f);t.value=Ke(t.value,f,o),n.value=Se(n.value,o),i.value=Se(i.value,o)}if(e){let o=vn(r,a);e.value=Ze(e.v` &&
             `alue,a,o),n.value=Ue(n.value,o),i.value=Ue(i.value,o)}}else if(i){if(t){let l=we(i.value,s);i.value=i.value.substring(l.length)}if(e){let l=we(e.value,s);e.value=e.value.substring(l.length)}}else if(t` &&
             `&&e){let l=we(e.value,s),[r,f]=Le(n.value,s),a=bn(l,r);n.value=Se(n.value,a);let o=vn(Se(l,a),f);n.value=Ue(n.value,o),e.value=Ze(e.value,l,o),t.value=Ke(t.value,l,l.slice(0,l.length-o.length))}else i` &&
             `f(e){let l=we(e.value,s),r=en(n.value,s),f=wn(r,l);n.value=Ue(n.value,f)}else if(t){let l=en(t.value,s),r=we(n.value,s),f=wn(l,r);n.value=Se(n.value,f)}}var Cn=class extends K{tokenize(n){let i=new Re` &&
             `gExp(``(\\r?\\n)|[${nn}]+|[^\\S\\n\\r]+|[^${nn}]``,"ug");return n.match(i)||[]}},ut=new Cn;function Nn(t,n,i){return ut.diff(t,n,i)}var Sn=class extends K{constructor(){super(...arguments),this.tokeni` &&
             `ze=li}equals(n,i,e){return e.ignoreWhitespace?((!e.newlineIsToken||!n.includes(``\n``))&&(n=n.trim()),(!e.newlineIsToken||!i.includes(``\n``))&&(i=i.trim())):e.ignoreNewlineAtEof&&!e.newlineIsToken&&(` &&
             `n.endsWith(``\n``)&&(n=n.slice(0,-1)),i.endsWith(``\n``)&&(i=i.slice(0,-1))),super.equals(n,i,e)}},ri=new Sn;function Ln(t,n,i){return ri.diff(t,n,i)}function li(t,n){n.stripTrailingCr&&(t=t.replace(/` &&
             `\r\n/g,``\n``));let i=[],e=t.split(/(\n|\r\n)/);e[e.length-1]||e.pop();for(let s=0;s<e.length;s++){let l=e[s];s%2&&!n.newlineIsToken?i[i.length-1]+=l:i.push(l)}return i}function oi(t){for(let n=0;n<t.` &&
             `length;n++)if(t[n]<" "||t[n]>"~"||t[n]==='"'||t[n]==="\\")return!0;return!1}function ue(t){if(!oi(t))return t;let n='"',i=(new TextEncoder).encode(t),e=0;for(;e<i.length;){let s=i[e];s===7?n+="\\a":s=` &&
             `==8?n+="\\b":s===9?n+="\\t":s===10?n+="\\n":s===11?n+="\\v":s===12?n+="\\f":s===13?n+="\\r":s===34?n+='\\"':s===92?n+="\\\\":s>=32&&s<=126?n+=String.fromCharCode(s):n+="\\"+s.toString(8).padStart(3,"0` &&
             `"),e++}return n+='"',n}var Tn={includeIndex:!0,includeUnderline:!0,includeFileHeaders:!0};function En(t,n,i,e,s,l,r){let f;r?typeof r=="function"?f={callback:r}:f=r:f={},typeof f.context>"u"&&(f.conte` &&
             `xt=4);let a=f.context;if(f.newlineIsToken)throw new Error("newlineIsToken may not be used with patch-generation functions, only with diffing functions");if(f.callback){let{callback:d}=f;Ln(i,e,Object.` &&
             `assign(Object.assign({},f),{callback:p=>{let c=o(p);d(c)}}))}else return o(Ln(i,e,f));function o(d){if(!d)return;d.push({value:"",lines:[]});function p(v){return v.map(function(N){return" "+N})}let c=` &&
             `[],u=0,m=0,g=[],x=1,D=1;for(let v=0;v<d.length;v++){let N=d[v],L=N.lines||ai(N.value);if(N.lines=L,N.added||N.removed){if(!u){let H=d[v-1];u=x,m=D,H&&(g=a>0?p(H.lines.slice(-a)):[],u-=g.length,m-=g.le`.
    result = result &&
             `ngth)}for(let H of L)g.push((N.added?"+":"-")+H);N.added?D+=L.length:x+=L.length}else{if(u)if(L.length<=a*2&&v<d.length-2)for(let H of p(L))g.push(H);else{let H=Math.min(L.length,a);for(let h of p(L.s` &&
             `lice(0,H)))g.push(h);let Z={oldStart:u,oldLines:x-u+H,newStart:m,newLines:D-m+H,lines:g};c.push(Z),u=0,m=0,g=[]}x+=L.length,D+=L.length}}for(let v of c)for(let N=0;N<v.lines.length;N++)v.lines[N].ends` &&
             `With(``\n``)?v.lines[N]=v.lines[N].slice(0,-1):(v.lines.splice(N+1,0,"\\ No newline at end of file"),N++);return{oldFileName:t,newFileName:n,oldHeader:s,newHeader:l,hunks:c}}}function tn(t,n){var i,e,` &&
             `s,l,r,f;if(n||(n=Tn),Array.isArray(t)){if(t.length>1&&!n.includeFileHeaders&&!t.every(d=>d.isGit))throw new Error("Cannot omit file headers on a multi-file patch. (The result would be unparseable; how` &&
             ` would a tool trying to apply the patch know which changes are to which file?)");return t.map(d=>tn(d,n)).join(``\n``)}let a=[];if(t.isGit){if(n=Tn,!t.oldFileName)throw new Error("oldFileName must be ` &&
             `specified for Git patches");if(!t.newFileName)throw new Error("newFileName must be specified for Git patches");let d=t.oldFileName,p=t.newFileName;t.isCreate&&d==="/dev/null"?d=p.replace(/^b\//,"a/"):` &&
             `t.isDelete&&p==="/dev/null"&&(p=d.replace(/^a\//,"b/")),a.push("diff --git "+ue(d)+" "+ue(p)),t.isDelete&&a.push("deleted file mode "+((i=t.oldMode)!==null&&i!==void 0?i:"100644")),t.isCreate&&a.push(` &&
             `"new file mode "+((e=t.newMode)!==null&&e!==void 0?e:"100644")),t.oldMode&&t.newMode&&!t.isDelete&&!t.isCreate&&(a.push("old mode "+t.oldMode),a.push("new mode "+t.newMode)),t.isRename&&(a.push("renam` &&
             `e from "+ue(((s=t.oldFileName)!==null&&s!==void 0?s:"").replace(/^a\//,""))),a.push("rename to "+ue(((l=t.newFileName)!==null&&l!==void 0?l:"").replace(/^b\//,"")))),t.isCopy&&(a.push("copy from "+ue(` &&
             `((r=t.oldFileName)!==null&&r!==void 0?r:"").replace(/^a\//,""))),a.push("copy to "+ue(((f=t.newFileName)!==null&&f!==void 0?f:"").replace(/^b\//,""))))}else n.includeIndex&&t.oldFileName==t.newFileNam` &&
             `e&&t.oldFileName!==void 0&&a.push("Index: "+t.oldFileName),n.includeUnderline&&a.push("===================================================================");let o=t.hunks.length>0;n.includeFileHeaders` &&
             `&&t.oldFileName!==void 0&&t.newFileName!==void 0&&(!t.isGit||o)&&(a.push("--- "+ue(t.oldFileName)+(t.oldHeader?"\t"+t.oldHeader:"")),a.push("+++ "+ue(t.newFileName)+(t.newHeader?"\t"+t.newHeader:"")))` &&
             `;for(let d=0;d<t.hunks.length;d++){let p=t.hunks[d],c=p.oldLines===0?p.oldStart-1:p.oldStart,u=p.newLines===0?p.newStart-1:p.newStart;a.push("@@ -"+c+","+p.oldLines+" +"+u+","+p.newLines+" @@");for(le` &&
             `t m of p.lines)a.push(m)}return a.join(``\n``)+``\n``}function Fn(t,n,i,e,s,l,r){if(typeof r=="function"&&(r={callback:r}),r?.callback){let{callback:f}=r;En(t,n,i,e,s,l,Object.assign(Object.assign({},` &&
             `r),{callback:a=>{f(a?tn(a,r.headerOptions):void 0)}}))}else{let f=En(t,n,i,e,s,l,r);return f?tn(f,r?.headerOptions):void 0}}function ai(t){let n=t.endsWith(``\n``),i=t.split(``\n``).map(e=>e+``\n``);r` &&
             `eturn n?i.pop():i.push(i.pop().slice(0,-1)),i}var di=["-","[","]","/","{","}","(",")","*","+","?",".","\\","^","$","|"],ds=RegExp("["+di.join("\\")+"]","g");function ke(t){return t&&t.replace(/\\/g,"/` &&
             `")}function ht(t){let n,i,e,s=0;for(n=0,e=t.length;n<e;n++)i=t.charCodeAt(n),s=(s<<5)-s+i,s|=0;return s}function sn(t){let n=t.length,i=-1/0;for(let e=0;e<n;e++)i=Math.max(i,t[e]);return i}function ci` &&
             `(t,n){if(t.length===0)return n.length;if(n.length===0)return t.length;let i=[],e;for(e=0;e<=n.length;e++)i[e]=[e];let s;for(s=0;s<=t.length;s++)i[0][s]=s;for(e=1;e<=n.length;e++)for(s=1;s<=t.length;s+` &&
             `+)n.charAt(e-1)===t.charAt(s-1)?i[e][s]=i[e-1][s-1]:i[e][s]=Math.min(i[e-1][s-1]+1,Math.min(i[e][s-1]+1,i[e-1][s]+1));return i[n.length][t.length]}var ui=1-Number.EPSILON;function Te(t){return(n,i)=>{` &&
             `let e=t(n).trim(),s=t(i).trim();return e.length===0&&s.length===0?ui:ci(e,s)/(e.length+s.length)}}function Ee(t){function n(e,s,l=new Map){let r=1/0,f;for(let a=0;a<e.length;++a)for(let o=0;o<s.length` &&
             `;++o){let d=JSON.stringify([e[a],s[o]]),p;l.has(d)&&(p=l.get(d))||(p=t(e[a],s[o]),l.set(d,p)),p<r&&(r=p,f={indexA:a,indexB:o,score:r})}return f}function i(e,s,l=0,r=new Map){let f=n(e,s,r);if(!f||e.le` &&
             `ngth+s.length<3)return[[e,s]];let a=e.slice(0,f.indexA),o=s.slice(0,f.indexB),d=[e[f.indexA]],p=[s[f.indexB]],c=f.indexA+1,u=f.indexB+1,m=e.slice(c),g=s.slice(u),x=i(a,o,l+1,r),D=i(d,p,l+1,r),v=i(m,g,` &&
             `l+1,r),N=D;return(f.indexA>0||f.indexB>0)&&(N=x.concat(N)),(e.length>c||s.length>u)&&(N=N.concat(v)),N}return i}var _={INSERTS:"d2h-ins",DELETES:"d2h-del",CONTEXT:"d2h-cntx",INFO:"d2h-info",INSERT_CHA` &&
             `NGES:"d2h-ins d2h-change",DELETE_CHANGES:"d2h-del d2h-change"},xe={matching:nt.NONE,matchWordsThreshold:.25,maxLineLengthHighlight:1e4,maxEditLengthHighlight:1e3,highlightBudget:void 0,diffStyle:tt.WO` &&
             `RD,colorScheme:ve.LIGHT,wrapLines:!1,showInvisibles:!1},ee="/",mt=Te(t=>t.value),hi=Ee(mt);function Ae(t){return t==="/dev/null"||t==="dev/null"}function pi(t){return t.replace(/(<ins[^>]*>([\s\S]*?)<` &&
             `\/ins>)/g,"")}function gi(t){return t.replace(/(<del[^>]*>([\s\S]*?)<\/del>)/g,"")}function Fe(t){switch(t){case O.CONTEXT:return _.CONTEXT;case O.INSERT:return _.INSERTS;case O.DELETE:return _.DELETE` &&
             `S}}function He(t){switch(t){case ve.DARK:return"d2h-dark-color-scheme";case ve.AUTO:return"d2h-auto-color-scheme";case ve.LIGHT:default:return"d2h-light-color-scheme"}}function mi(t,n){return t?n??2:1` &&
             `}var bi={"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#x27;","/":"&#x2F;"},vi=/[&<>"'/]/,wi=/[&<>"'/]/g;function ne(t){return vi.test(t)?t.replace(wi,n=>bi[n]):t}var xi=/[\u0000-\u0008\u000a-\` &&
             `u001f\u007f]/g,yi=9216,Ci="\u2421";function Ni(t){return t.replace(xi,n=>{let i=n.charCodeAt(0);return``<span class="d2h-invisible">${i===127?Ci:String.fromCharCode(yi+i)}</span>``})}function rn(t,n){` &&
             `return n?Ni(t):t.includes("\r")?t.replace(/\r/g,"").replace(/<(ins|del)[^>]*><\/\1>/g,""):t}function Be(t){return Object.assign(Object.assign({},X(t,!1)),{type:_.CONTEXT})}function X(t,n,i=!0,e){let s` &&
             `=mi(n,e);return{prefix:t.substring(0,s),content:i?ne(t.substring(s)):t.substring(s)}}function ye(t){let n=ke(t.oldName),i=ke(t.newName);if(n!==i&&!Ae(n)&&!Ae(i)){let e=[],s=[],l=n.split(ee),r=i.split(` &&
             `ee),f=l.length,a=r.length,o=0,d=f-1,p=a-1;for(;o<d&&o<p&&l[o]===r[o];)e.push(r[o]),o+=1;for(;d>o&&p>o&&l[d]===r[p];)s.unshift(r[p]),d-=1,p-=1;let c=e.join(ee),u=s.join(ee),m=l.slice(o,d+1).join(ee),g=` &&
             `r.slice(o,p+1).join(ee);return c.length&&u.length?c+ee+"{"+m+" \u2192 "+g+"}"+ee+u:c.length?c+ee+"{"+m+" \u2192 "+g+"}":u.length?"{"+m+" \u2192 "+g+"}"+ee+u:n+" \u2192 "+i}else return Ae(i)?n:i}functi` &&
             `on De(t){return``d2h-${ht(ye(t)).toString().slice(-6)}``}function Pe(t){if(t.isRename||t.isCopy)return"file-renamed";if(t.isNew)return"file-added";if(t.isDeleted)return"file-deleted";if(t.newName!==t.` &&
             `oldName){let n=ke(t.oldName),i=ke(t.newName),e=Ae(n),s=Ae(i);if(e&&!s)return"file-added";if(s&&!e)return"file-deleted";if(!e&&!s&&n!==i)return"file-renamed"}return"file-changed"}var Si=1e7,Li=100;func` &&
             `tion ln(t,n={}){if(n.highlightBudget!==void 0)return{remaining:n.highlightBudget};let i=0;return t.forEach(e=>e.blocks.forEach(s=>s.lines.forEach(l=>i+=l.content.length+1))),{remaining:Math.max(Si,Li*` &&
             `i)}}function pt(t,n){return{oldLine:{prefix:t.prefix,content:ne(t.content)},newLine:{prefix:n.prefix,content:ne(n.content)}}}function Ti(t,n,i,e,s){let l={maxEditLength:e},r=i==="char"?mn(t,n,l):Nn(t,` &&
             `n,l);if(r===void 0){s.remaining-=(t.length+n.length)*e;return}let f=0,a=0;return r.forEach(o=>{var d;let p=(d=o.count)!==null&&d!==void 0?d:0;f+=o.added||o.removed?p:2*p,(o.added||o.removed)&&(a+=p)})` &&
             `,s.remaining-=f*a,r}var Ei=2500,gt=t=>t.reduce((n,i)=>n+i.value.length,0);function Fi(t,n,i){let e=t.filter(a=>a.removed),s=t.filter(a=>a.added),l=2*gt(s)*gt(e);if(Number.isFinite(i.remaining)&&s.leng` &&
             `th*e.length>Ei||l>i.remaining)return[];i.remaining-=l;let f=[];return hi(s,e).forEach(a=>{a[0].length===1&&a[1].length===1&&mt(a[0][0],a[1][0])<n&&(f.push(a[0][0]),f.push(a[1][0]))}),f}function on(t,n` &&
             `,i,e=0){return i?.isTooBig&&typeof n.diffTooBigMessage=="function"?n.diffTooBigMessage(e,i):ne(t)}function an(t,n,i,e={},s={remaining:1/0},l){let{matching:r,maxLineLengthHighlight:f,maxEditLengthHighl` &&
             `ight:a,matchWordsThreshold:o,diffStyle:d}=Object.assign(Object.assign({},xe),e),p=X(t,i,!1,l),c=X(n,i,!1,l);if(p.content.length>f||c.content.length>f||s.remaining<=0)return pt(p,c);let u=Ti(p.content,` &&
             `c.content,d,a,s);if(u===void 0)return pt(p,c);let m=[];d==="word"&&r==="words"&&m.push(...Fi(u,o,s));let g=u.reduce((x,D)=>{let v=D.added?"ins":D.removed?"del":null,N=m.indexOf(D)>-1?' class="d2h-chan` &&
             `ge"':"",L=ne(D.value);return v!==null?``${x}<${v}${N}>${L}</${v}>``:``${x}${L}``},"");return{oldLine:{prefix:p.prefix,content:pi(g)},newLine:{prefix:c.prefix,content:gi(g)}}}var bt="file-summary",Hi="` &&
             `icon",Di={colorScheme:xe.colorScheme},fn=class{constructor(n,i={}){this.hoganUtils=n,this.config=Object.assign(Object.assign({},Di),i)}render(n){let i=n.map(e=>this.hoganUtils.render(bt,"line",{fileHt` &&
             `mlId:De(e),oldName:e.oldName,newName:e.newName,fileName:ye(e),deletedLines:"-"+e.deletedLines,addedLines:"+"+e.addedLines},{fileIcon:this.hoganUtils.template(Hi,Pe(e))})).join(``\n``);return this.hoga` &&
             `nUtils.render(bt,"wrapper",{colorScheme:He(this.config.colorScheme),filesNumber:n.length,files:i})}};var Pn=Object.assign(Object.assign({},xe),{renderNothingWhenEmpty:!1,matchingMaxComparisons:2500,ma` &&
             `xLineSizeInBlockForComparison:200}),Re="generic",vt="line-by-line",Pi="icon",Wi="tag",je=class{constructor(n,i={}){this.highlightBudget={remaining:1/0},this.hoganUtils=n,this.config=Object.assign(Obje` &&
             `ct.assign({},Pn),i)}render(n){this.highlightBudget=ln(n,this.config);let i=n.map((e,s)=>{let l;return e.blocks.length?l=this.generateFileHtml(e,s):l=this.generateEmptyDiff(),this.makeFileDiffHtml(e,l)` &&
             `}).join(``\n``);return this.highlightBudget={remaining:1/0},this.hoganUtils.render(Re,"wrapper",{colorScheme:He(this.config.colorScheme),content:i})}makeFileDiffHtml(n,i){if(this.config.renderNothingW` &&
             `henEmpty&&Array.isArray(n.blocks)&&n.blocks.length===0)return"";let e=this.hoganUtils.template(vt,"file-diff"),s=this.hoganUtils.template(Re,"file-path"),l=this.hoganUtils.template(Pi,"file"),r=this.h` &&
             `oganUtils.template(Wi,Pe(n));return e.render(Object.assign(Object.assign({file:n,fileHtmlId:De(n),diffs:i},this.config.wrapLines===!0?{wrapLines:!0}:{}),{filePath:s.render({fileDiffName:ye(n)},{fileIc` &&
             `on:l,fileTag:r})}))}generateEmptyDiff(){return this.hoganUtils.render(Re,"empty-diff",{contentClass:"d2h-code-line",CSSLineClass:_})}generateFileHtml(n,i=0){let e=Ee(Te(s=>X(s.content,n.isCombined,!0,` &&
             `n.parentCount).content));return n.blocks.map(s=>{let l=this.hoganUtils.render(Re,"block-header",{CSSLineClass:_,blockHeader:on(s.header,this.config,n,i),lineClass:"d2h-code-linenumber",contentClass:"d` &&
             `2h-code-line"});return this.applyLineGroupping(s).forEach(([r,f,a])=>{if(f.length&&a.length&&!r.length)this.applyRematchMatching(f,a,e).map(([o,d])=>{let{left:p,right:c}=this.processChangedLines(n,n.i` &&
             `sCombined,o,d);l+=p,l+=c});else if(r.length)r.forEach(o=>{let{prefix:d,content:p}=X(o.content,n.isCombined,!0,n.parentCount);l+=this.generateSingleLineHtml(n,{type:_.CONTEXT,prefix:d,content:p,oldNumb` &&
             `er:o.oldNumber,newNumber:o.newNumber}),l+=this.generateNoNewlineHtml(n,o.noNewline)});else if(f.length||a.length){let{left:o,right:d}=this.processChangedLines(n,n.isCombined,f,a);l+=o,l+=d}else consol` &&
             `e.error("Unknown state reached while processing groups of lines",r,f,a)}),l}).join(``\n``)}applyLineGroupping(n){let i=[],e=[],s=[];for(let l=0;l<n.lines.length;l++){let r=n.lines[l];(r.type!==O.INSER` &&
             `T&&s.length||r.type===O.CONTEXT&&e.length>0)&&(i.push([[],e,s]),e=[],s=[]),r.type===O.CONTEXT?i.push([[r],[],[]]):r.type===O.INSERT&&e.length===0?i.push([[],[],[r]]):r.type===O.INSERT&&e.length>0?s.pu` &&
             `sh(r):r.type===O.DELETE&&e.push(r)}return(e.length||s.length)&&i.push([[],e,s]),i}applyRematchMatching(n,i,e){let s=n.length*i.length,l=sn(n.concat(i).map(f=>f.content.length));return s<this.config.ma` &&
             `tchingMaxComparisons&&l<this.config.maxLineSizeInBlockForComparison&&(this.config.matching==="lines"||this.config.matching==="words")?e(n,i):[[n,i]]}processChangedLines(n,i,e,s){let l={right:"",left:"` &&
             `"},r=Math.max(e.length,s.length);for(let f=0;f<r;f++){let a=e[f],o=s[f],d=a!==void 0&&o!==void 0?an(a.content,o.content,i,this.config,this.highlightBudget,n.parentCount):void 0,p=a!==void 0?Object.ass` &&
             `ign(Object.assign({},d!==void 0?{prefix:d.oldLine.prefix,content:d.oldLine.content,type:_.DELETE_CHANGES}:Object.assign(Object.assign({},X(a.content,i,!0,n.parentCount)),{type:Fe(a.type)})),{oldNumber` &&
             `:a.oldNumber,newNumber:a.newNumber}):void 0,c=o!==void 0&&o.newNumber!==void 0?Object.assign(Object.assign({},d!==void 0?{prefix:d.newLine.prefix,content:d.newLine.content,type:_.INSERT_CHANGES}:Objec` &&
             `t.assign(Object.assign({},X(o.content,i,!0,n.parentCount)),{type:Fe(o.type)})),{oldNumber:o.oldNumber,newNumber:o.newNumber}):void 0,{left:u,right:m}=this.generateLineHtml(n,p,c);l.left+=u+this.genera` &&
             `teNoNewlineHtml(n,a?.noNewline),l.right+=m+this.generateNoNewlineHtml(n,o?.noNewline)}return l}generateNoNewlineHtml(n,i){return i===void 0?"":this.generateSingleLineHtml(n,Be(i))}generateLineHtml(n,i` &&
             `,e){return{left:this.generateSingleLineHtml(n,i),right:this.generateSingleLineHtml(n,e)}}generateSingleLineHtml(n,i){if(i===void 0)return"";let e=this.hoganUtils.render(vt,"numbers",{oldNumber:i.oldNu` &&
             `mber||"",newNumber:i.newNumber||""});return this.hoganUtils.render(Re,"line",{type:i.type,lineClass:"d2h-code-linenumber",contentClass:"d2h-code-line",prefix:i.prefix===" "?"&nbsp;":ne(i.prefix),conte` &&
             `nt:rn(i.content,this.config.showInvisibles),lineNumber:e,line:i,file:n})}};var In=Object.assign(Object.assign({},xe),{renderNothingWhenEmpty:!1,matchingMaxComparisons:2500,maxLineSizeInBlockForCompari` &&
             `son:200}),ze="generic",Wn="side-by-side",Ii="icon",Oi="tag",_e=class{constructor(n,i={}){this.highlightBudget={remaining:1/0},this.hoganUtils=n,this.config=Object.assign(Object.assign({},In),i)}render` &&
             `(n){this.highlightBudget=ln(n,this.config);let i=n.map((e,s)=>{let l;return e.blocks.length?l=this.generateFileHtml(e,s):l=this.generateEmptyDiff(),this.makeFileDiffHtml(e,l)}).join(``\n``);return thi` &&
             `s.highlightBudget={remaining:1/0},this.hoganUtils.render(ze,"wrapper",{colorScheme:He(this.config.colorScheme),content:i})}makeFileDiffHtml(n,i){if(this.config.renderNothingWhenEmpty&&Array.isArray(n.` &&
             `blocks)&&n.blocks.length===0)return"";let e=this.hoganUtils.template(Wn,this.config.wrapLines===!0?"wrapped-file-diff":"file-diff"),s=this.hoganUtils.template(ze,"file-path"),l=this.hoganUtils.templat` &&
             `e(Ii,"file"),r=this.hoganUtils.template(Oi,Pe(n));return e.render({file:n,fileHtmlId:De(n),diffs:i,filePath:s.render({fileDiffName:ye(n)},{fileIcon:l,fileTag:r})})}generateEmptyDiff(){return this.conf` &&
             `ig.wrapLines===!0?{left:this.generateWrappedInfoHtml("File without changes"),right:""}:{right:"",left:this.hoganUtils.render(ze,"empty-diff",{contentClass:"d2h-code-side-line",CSSLineClass:_})}}genera` &&
             `teFileHtml(n,i=0){let e=Ee(Te(s=>X(s.content,n.isCombined,!0,n.parentCount).content));return n.blocks.map(s=>{let l={left:this.makeHeaderHtml(s.header,n,i),right:this.config.wrapLines===!0?"":this.mak` &&
             `eHeaderHtml("")};return this.applyLineGroupping(s).forEach(([r,f,a])=>{if(f.length&&a.length&&!r.length)this.applyRematchMatching(f,a,e).map(([o,d])=>{let{left:p,right:c}=this.processChangedLines(n.is` &&
             `Combined,o,d,n.parentCount);l.left+=p,l.right+=c});else if(r.length)r.forEach(o=>{let{prefix:d,content:p}=X(o.content,n.isCombined,!0,n.parentCount),{left:c,right:u}=this.generateLineHtml({type:_.CONT` &&
             `EXT,prefix:d,content:p,number:o.oldNumber},{type:_.CONTEXT,prefix:d,content:p,number:o.newNumber});l.left+=c,l.right+=u,this.appendNoNewlineHtml(l,o.noNewline,o.noNewline)});else if(f.length||a.length`.
    result = result &&
             `){let{left:o,right:d}=this.processChangedLines(n.isCombined,f,a,n.parentCount);l.left+=o,l.right+=d}else console.error("Unknown state reached while processing groups of lines",r,f,a)}),l}).reduce((s,l` &&
             `)=>({left:s.left+l.left,right:s.right+l.right}),{left:"",right:""})}applyLineGroupping(n){let i=[],e=[],s=[];for(let l=0;l<n.lines.length;l++){let r=n.lines[l];(r.type!==O.INSERT&&s.length||r.type===O` &&
             `.CONTEXT&&e.length>0)&&(i.push([[],e,s]),e=[],s=[]),r.type===O.CONTEXT?i.push([[r],[],[]]):r.type===O.INSERT&&e.length===0?i.push([[],[],[r]]):r.type===O.INSERT&&e.length>0?s.push(r):r.type===O.DELETE` &&
             `&&e.push(r)}return(e.length||s.length)&&i.push([[],e,s]),i}applyRematchMatching(n,i,e){let s=n.length*i.length,l=sn(n.concat(i).map(f=>f.content.length));return s<this.config.matchingMaxComparisons&&l` &&
             `<this.config.maxLineSizeInBlockForComparison&&(this.config.matching==="lines"||this.config.matching==="words")?e(n,i):[[n,i]]}makeHeaderHtml(n,i,e=0){let s=on(n,this.config,i,e);return this.config.wra` &&
             `pLines===!0?this.generateWrappedInfoHtml(s):this.hoganUtils.render(ze,"block-header",{CSSLineClass:_,blockHeader:s,lineClass:"d2h-code-side-linenumber",contentClass:"d2h-code-side-line"})}processChang` &&
             `edLines(n,i,e,s){let l={right:"",left:""},r=Math.max(i.length,e.length);for(let f=0;f<r;f++){let a=i[f],o=e[f],d=a!==void 0&&o!==void 0?an(a.content,o.content,n,this.config,this.highlightBudget,s):voi` &&
             `d 0,p=a!==void 0?Object.assign(Object.assign({},d!==void 0?{prefix:d.oldLine.prefix,content:d.oldLine.content,type:_.DELETE_CHANGES}:Object.assign(Object.assign({},X(a.content,n,!0,s)),{type:Fe(a.type` &&
             `)})),{number:a.oldNumber}):void 0,c=o!==void 0&&o.newNumber!==void 0?Object.assign(Object.assign({},d!==void 0?{prefix:d.newLine.prefix,content:d.newLine.content,type:_.INSERT_CHANGES}:Object.assign(O` &&
             `bject.assign({},X(o.content,n,!0,s)),{type:Fe(o.type)})),{number:o.newNumber}):void 0,{left:u,right:m}=this.generateLineHtml(p,c);l.left+=u,l.right+=m,this.appendNoNewlineHtml(l,a?.noNewline,o?.noNewl` &&
             `ine)}return l}appendNoNewlineHtml(n,i,e){if(i===void 0&&e===void 0)return;let{left:s,right:l}=this.generateLineHtml(i===void 0?void 0:Be(i),e===void 0?void 0:Be(e));n.left+=s,n.right+=l}generateLineHt` &&
             `ml(n,i){return this.config.wrapLines===!0?{left:this.generateWrappedLineHtml(n,i),right:""}:{left:this.generateSingleHtml(n),right:this.generateSingleHtml(i)}}generateSingleHtml(n){return this.hoganUt` &&
             `ils.render(ze,"line",this.lineTemplateData(n))}generateWrappedLineHtml(n,i){return this.hoganUtils.render(Wn,"wrapped-line",{sides:[this.lineTemplateData(n),this.lineTemplateData(i)]})}generateWrapped` &&
             `InfoHtml(n){return this.hoganUtils.render(Wn,"wrapped-info",{content:n})}lineTemplateData(n){var i;let e="d2h-code-side-linenumber",s="d2h-code-side-line",l=(i=n?.number)!==null&&i!==void 0?i:void 0;r` &&
             `eturn{type:n?.type||``${_.CONTEXT} d2h-emptyplaceholder``,lineClass:n!==void 0?e:``${e} d2h-code-side-emptyplaceholder``,contentClass:n!==void 0?s:``${s} d2h-code-side-emptyplaceholder``,prefix:n?.pre` &&
             `fix===" "?"&nbsp;":n&&ne(n.prefix),content:n!==void 0?rn(n.content,this.config.showInvisibles):void 0,lineNumber:l===void 0?void 0:ne(String(l))}}};var kn=jn(Un());var M=jn(Un());var Ct=new Error("A t` &&
             `emplate value is a function, which Hogan renders as a lambda");function Nt(t){if(typeof t=="function")throw Ct;return t}function St(t,n){return n!==null&&typeof n=="object"?n[t]:void 0}function T(t,n)` &&
             `{for(let i=t.length-1;i>=0;i--){let e=St(n,t[i]);if(e!==void 0)return Nt(e)}return""}function te(t,n){let i=T(t,n[0]);for(let e=1;e<n.length;e++){let s=St(n[e],i);i=s===void 0?"":Nt(s)}return i}functi` &&
             `on he(t){return!(Array.isArray(t)&&t.length===0)&&!!t}function oe(t,n){return he(t)?(n.push(typeof t=="object"?t:n[n.length-1]),!0):!1}function ae(t){let n=t[t.length-1];return Array.isArray(n)?n:void` &&
             ` 0}function j(t){return String(t??"")}var Ui={"&":"&amp;","<":"&lt;",">":"&gt;","'":"&#39;",'"':"&quot;"},ki=/[&<>"']/,Ai=/[&<>"']/g;function P(t){let n=j(t);return ki.test(n)?n.replace(Ai,i=>Ui[i]):n` &&
             `}function B(t){return n=>{try{return t([n])}catch(i){if(i===Ct)return;throw i}}}var I={},U={};I["file-summary-line"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<l` &&
             `i class="d2h-file-list-line">'),e.b(``\n``+i),e.b('    <span class="d2h-file-name-wrapper">'),e.b(``\n``+i),e.b(e.rp("<fileIcon0",t,n,"      ")),e.b('      <a href="#'),e.b(e.v(e.f("fileHtmlId",t,n,0)` &&
             `)),e.b('" class="d2h-file-name">'),e.b(e.v(e.f("fileName",t,n,0))),e.b("</a>"),e.b(``\n``+i),e.b('      <span class="d2h-file-stats">'),e.b(``\n``+i),e.b('          <span class="d2h-lines-added">'),e.` &&
             `b(e.v(e.f("addedLines",t,n,0))),e.b("</span>"),e.b(``\n``+i),e.b('          <span class="d2h-lines-deleted">'),e.b(e.v(e.f("deletedLines",t,n,0))),e.b("</span>"),e.b(``\n``+i),e.b("      </span>"),e.b` &&
             `(``\n``+i),e.b("    </span>"),e.b(``\n``+i),e.b("</li>"),e.fl()},partials:{"<fileIcon0":{name:"fileIcon",partials:{},subs:{}}},subs:{}});I["file-summary-wrapper"]=new M.default.Template({code:function` &&
             `(t,n,i){var e=this;return e.b(i=i||""),e.b('<div class="d2h-file-list-wrapper '),e.b(e.v(e.f("colorScheme",t,n,0))),e.b('">'),e.b(``\n``+i),e.b('    <div class="d2h-file-list-header">'),e.b(``\n``+i),` &&
             `e.b('        <span class="d2h-file-list-title">Files changed ('),e.b(e.v(e.f("filesNumber",t,n,0))),e.b(")</span>"),e.b(``\n``+i),e.b('        <a class="d2h-file-switch d2h-hide">hide</a>'),e.b(``\n``` &&
             `+i),e.b('        <a class="d2h-file-switch d2h-show">show</a>'),e.b(``\n``+i),e.b("    </div>"),e.b(``\n``+i),e.b('    <ol class="d2h-file-list">'),e.b(``\n``+i),e.b("    "),e.b(e.t(e.f("files",t,n,0)` &&
             `)),e.b(``\n``+i),e.b("    </ol>"),e.b(``\n``+i),e.b("</div>"),e.fl()},partials:{},subs:{}});U["file-summary-wrapper"]=B(t=>{let n="";return n+='<div class="d2h-file-list-wrapper ',n+=P(T(t,"colorSchem` &&
             `e")),n+=``">\n    <div class="d2h-file-list-header">\n        <span class="d2h-file-list-title">Files changed (``,n+=P(T(t,"filesNumber")),n+=``)</span>\n        <a class="d2h-file-switch d2h-hide">hi` &&
             `de</a>\n        <a class="d2h-file-switch d2h-show">show</a>\n    </div>\n    <ol class="d2h-file-list">\n    ``,n+=j(T(t,"files")),n+=``\n    </ol>\n</div>``,n});I["generic-block-header"]=new M.defau` &&
             `lt.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b("<tr>"),e.b(``\n``+i),e.b('    <td class="'),e.b(e.v(e.f("lineClass",t,n,0))),e.b(" "),e.b(e.v(e.d("CSSLineClass.INFO",t,n,0))),e.b` &&
             `('"></td>'),e.b(``\n``+i),e.b('    <td class="'),e.b(e.v(e.d("CSSLineClass.INFO",t,n,0))),e.b('">'),e.b(``\n``+i),e.b('        <div class="'),e.b(e.v(e.f("contentClass",t,n,0))),e.b('">'),e.s(e.f("blo` &&
             `ckHeader",t,n,1),t,n,0,156,173,"{{ }}")&&(e.rs(t,n,function(s,l,r){r.b(r.t(r.f("blockHeader",s,l,0)))}),t.pop()),e.s(e.f("blockHeader",t,n,1),t,n,1,0,0,"")||e.b("&nbsp;"),e.b("</div>"),e.b(``\n``+i),e` &&
             `.b("    </td>"),e.b(``\n``+i),e.b("</tr>"),e.fl()},partials:{},subs:{}});U["generic-block-header"]=B(t=>{let n="";if(n+=``<tr>\n    <td class="``,n+=P(T(t,"lineClass")),n+=" ",n+=P(te(t,["CSSLineClass` &&
             `","INFO"])),n+=``"></td>\n    <td class="``,n+=P(te(t,["CSSLineClass","INFO"])),n+=``">\n        <div class="``,n+=P(T(t,"contentClass")),n+='">',oe(T(t,"blockHeader"),t)){let i=ae(t);for(let e=0;e<(i` &&
             `?i.length:1);e++)i&&t.push(i[e]),n+=j(T(t,"blockHeader")),i&&t.pop();t.pop()}return he(T(t,"blockHeader"))||(n+="&nbsp;"),n+=``</div>\n    </td>\n</tr>``,n});I["generic-empty-diff"]=new M.default.Temp` &&
             `late({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b("<tr>"),e.b(``\n``+i),e.b('    <td class="'),e.b(e.v(e.d("CSSLineClass.INFO",t,n,0))),e.b('">'),e.b(``\n``+i),e.b('        <div class="'),` &&
             `e.b(e.v(e.f("contentClass",t,n,0))),e.b('">'),e.b(``\n``+i),e.b("            File without changes"),e.b(``\n``+i),e.b("        </div>"),e.b(``\n``+i),e.b("    </td>"),e.b(``\n``+i),e.b("</tr>"),e.fl()` &&
             `},partials:{},subs:{}});U["generic-empty-diff"]=B(t=>{let n="";return n+=``<tr>\n    <td class="``,n+=P(te(t,["CSSLineClass","INFO"])),n+=``">\n        <div class="``,n+=P(T(t,"contentClass")),n+=``">` &&
             `\n            File without changes\n        </div>\n    </td>\n</tr>``,n});I["generic-file-path"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<span class="d2h-file` &&
             `-name-wrapper">'),e.b(``\n``+i),e.b(e.rp("<fileIcon0",t,n,"    ")),e.b('    <span class="d2h-file-name">'),e.b(e.v(e.f("fileDiffName",t,n,0))),e.b("</span>"),e.b(``\n``+i),e.b(e.rp("<fileTag1",t,n,"  ` &&
             `  ")),e.b("</span>"),e.b(``\n``+i),e.b('<label class="d2h-file-collapse">'),e.b(``\n``+i),e.b('    <input class="d2h-file-collapse-input" type="checkbox" name="viewed" value="viewed">'),e.b(``\n``+i),` &&
             `e.b("    Viewed"),e.b(``\n``+i),e.b("</label>"),e.fl()},partials:{"<fileIcon0":{name:"fileIcon",partials:{},subs:{}},"<fileTag1":{name:"fileTag",partials:{},subs:{}}},subs:{}});I["generic-line"]=new M` &&
             `.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b("<tr>"),e.b(``\n``+i),e.b('    <td class="'),e.b(e.v(e.f("lineClass",t,n,0))),e.b(" "),e.b(e.v(e.f("type",t,n,0))),e.b('">'),` &&
             `e.b(``\n``+i),e.b("      "),e.b(e.t(e.f("lineNumber",t,n,0))),e.b(``\n``+i),e.b("    </td>"),e.b(``\n``+i),e.b('    <td class="'),e.b(e.v(e.f("type",t,n,0))),e.b('">'),e.b(``\n``+i),e.b('        <div ` &&
             `class="'),e.b(e.v(e.f("contentClass",t,n,0))),e.b('">'),e.b(``\n``+i),e.s(e.f("prefix",t,n,1),t,n,0,162,238,"{{ }}")&&(e.rs(t,n,function(s,l,r){r.b('            <span class="d2h-code-line-prefix">'),r` &&
             `.b(r.t(r.f("prefix",s,l,0))),r.b("</span>"),r.b(``\n``+i)}),t.pop()),e.s(e.f("prefix",t,n,1),t,n,1,0,0,"")||(e.b('            <span class="d2h-code-line-prefix">&nbsp;</span>'),e.b(``\n``+i)),e.s(e.f(` &&
             `"content",t,n,1),t,n,0,371,445,"{{ }}")&&(e.rs(t,n,function(s,l,r){r.b('            <span class="d2h-code-line-ctn">'),r.b(r.t(r.f("content",s,l,0))),r.b("</span>"),r.b(``\n``+i)}),t.pop()),e.s(e.f("c` &&
             `ontent",t,n,1),t,n,1,0,0,"")||(e.b('            <span class="d2h-code-line-ctn"><br></span>'),e.b(``\n``+i)),e.b("        </div>"),e.b(``\n``+i),e.b("    </td>"),e.b(``\n``+i),e.b("</tr>"),e.fl()},par` &&
             `tials:{},subs:{}});U["generic-line"]=B(t=>{let n="";if(n+=``<tr>\n    <td class="``,n+=P(T(t,"lineClass")),n+=" ",n+=P(T(t,"type")),n+=``">\n      ``,n+=j(T(t,"lineNumber")),n+=``\n    </td>\n    <td ` &&
             `class="``,n+=P(T(t,"type")),n+=``">\n        <div class="``,n+=P(T(t,"contentClass")),n+=``">\n``,oe(T(t,"prefix"),t)){let i=ae(t);for(let e=0;e<(i?i.length:1);e++)i&&t.push(i[e]),n+='            <spa` &&
             `n class="d2h-code-line-prefix">',n+=j(T(t,"prefix")),n+=``</span>\n``,i&&t.pop();t.pop()}if(he(T(t,"prefix"))||(n+=``            <span class="d2h-code-line-prefix">&nbsp;</span>\n``),oe(T(t,"content")` &&
             `,t)){let i=ae(t);for(let e=0;e<(i?i.length:1);e++)i&&t.push(i[e]),n+='            <span class="d2h-code-line-ctn">',n+=j(T(t,"content")),n+=``</span>\n``,i&&t.pop();t.pop()}return he(T(t,"content"))||` &&
             `(n+=``            <span class="d2h-code-line-ctn"><br></span>\n``),n+=``        </div>\n    </td>\n</tr>``,n});I["generic-wrapper"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i` &&
             `=i||""),e.b('<div class="d2h-wrapper '),e.b(e.v(e.f("colorScheme",t,n,0))),e.b('">'),e.b(``\n``+i),e.b("    "),e.b(e.t(e.f("content",t,n,0))),e.b(``\n``+i),e.b("</div>"),e.fl()},partials:{},subs:{}});` &&
             `U["generic-wrapper"]=B(t=>{let n="";return n+='<div class="d2h-wrapper ',n+=P(T(t,"colorScheme")),n+=``">\n    ``,n+=j(T(t,"content")),n+=``\n</div>``,n});I["icon-file-added"]=new M.default.Template({` &&
             `code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<svg aria-hidden="true" class="d2h-icon d2h-added" height="16" title="added" version="1.1" viewBox="0 0 14 16"'),e.b(``\n``+i),e.b('     width=` &&
             `"14">'),e.b(``\n``+i),e.b('    <path d="M13 1H1C0.45 1 0 1.45 0 2v12c0 0.55 0.45 1 1 1h12c0.55 0 1-0.45 1-1V2c0-0.55-0.45-1-1-1z m0 13H1V2h12v12zM6 9H3V7h3V4h2v3h3v2H8v3H6V9z"></path>'),e.b(``\n``+i),` &&
             `e.b("</svg>"),e.fl()},partials:{},subs:{}});U["icon-file-added"]=B(()=>{let t="";return t+=``<svg aria-hidden="true" class="d2h-icon d2h-added" height="16" title="added" version="1.1" viewBox="0 0 14 ` &&
             `16"\n     width="14">\n    <path d="M13 1H1C0.45 1 0 1.45 0 2v12c0 0.55 0.45 1 1 1h12c0.55 0 1-0.45 1-1V2c0-0.55-0.45-1-1-1z m0 13H1V2h12v12zM6 9H3V7h3V4h2v3h3v2H8v3H6V9z"></path>\n</svg>``,t});I["ico` &&
             `n-file-changed"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<svg aria-hidden="true" class="d2h-icon d2h-changed" height="16" title="modified" version="1.1"'),e.b(` &&
             ```\n``+i),e.b('     viewBox="0 0 14 16" width="14">'),e.b(``\n``+i),e.b('    <path d="M13 1H1C0.45 1 0 1.45 0 2v12c0 0.55 0.45 1 1 1h12c0.55 0 1-0.45 1-1V2c0-0.55-0.45-1-1-1z m0 13H1V2h12v12zM4 8c0-1.` &&
             `66 1.34-3 3-3s3 1.34 3 3-1.34 3-3 3-3-1.34-3-3z"></path>'),e.b(``\n``+i),e.b("</svg>"),e.fl()},partials:{},subs:{}});U["icon-file-changed"]=B(()=>{let t="";return t+=``<svg aria-hidden="true" class="d` &&
             `2h-icon d2h-changed" height="16" title="modified" version="1.1"\n     viewBox="0 0 14 16" width="14">\n    <path d="M13 1H1C0.45 1 0 1.45 0 2v12c0 0.55 0.45 1 1 1h12c0.55 0 1-0.45 1-1V2c0-0.55-0.45-1-` &&
             `1-1z m0 13H1V2h12v12zM4 8c0-1.66 1.34-3 3-3s3 1.34 3 3-1.34 3-3 3-3-1.34-3-3z"></path>\n</svg>``,t});I["icon-file-deleted"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),` &&
             `e.b('<svg aria-hidden="true" class="d2h-icon d2h-deleted" height="16" title="removed" version="1.1"'),e.b(``\n``+i),e.b('     viewBox="0 0 14 16" width="14">'),e.b(``\n``+i),e.b('    <path d="M13 1H1C` &&
             `0.45 1 0 1.45 0 2v12c0 0.55 0.45 1 1 1h12c0.55 0 1-0.45 1-1V2c0-0.55-0.45-1-1-1z m0 13H1V2h12v12zM11 9H3V7h8v2z"></path>'),e.b(``\n``+i),e.b("</svg>"),e.fl()},partials:{},subs:{}});U["icon-file-delete` &&
             `d"]=B(()=>{let t="";return t+=``<svg aria-hidden="true" class="d2h-icon d2h-deleted" height="16" title="removed" version="1.1"\n     viewBox="0 0 14 16" width="14">\n    <path d="M13 1H1C0.45 1 0 1.45` &&
             ` 0 2v12c0 0.55 0.45 1 1 1h12c0.55 0 1-0.45 1-1V2c0-0.55-0.45-1-1-1z m0 13H1V2h12v12zM11 9H3V7h8v2z"></path>\n</svg>``,t});I["icon-file-renamed"]=new M.default.Template({code:function(t,n,i){var e=this` &&
             `;return e.b(i=i||""),e.b('<svg aria-hidden="true" class="d2h-icon d2h-moved" height="16" title="renamed" version="1.1"'),e.b(``\n``+i),e.b('     viewBox="0 0 14 16" width="14">'),e.b(``\n``+i),e.b('  ` &&
             `  <path d="M6 9H3V7h3V4l5 4-5 4V9z m8-7v12c0 0.55-0.45 1-1 1H1c-0.55 0-1-0.45-1-1V2c0-0.55 0.45-1 1-1h12c0.55 0 1 0.45 1 1z m-1 0H1v12h12V2z"></path>'),e.b(``\n``+i),e.b("</svg>"),e.fl()},partials:{},` &&
             `subs:{}});U["icon-file-renamed"]=B(()=>{let t="";return t+=``<svg aria-hidden="true" class="d2h-icon d2h-moved" height="16" title="renamed" version="1.1"\n     viewBox="0 0 14 16" width="14">\n    <pa` &&
             `th d="M6 9H3V7h3V4l5 4-5 4V9z m8-7v12c0 0.55-0.45 1-1 1H1c-0.55 0-1-0.45-1-1V2c0-0.55 0.45-1 1-1h12c0.55 0 1 0.45 1 1z m-1 0H1v12h12V2z"></path>\n</svg>``,t});I["icon-file"]=new M.default.Template({co` &&
             `de:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<svg aria-hidden="true" class="d2h-icon" height="16" version="1.1" viewBox="0 0 12 16" width="12">'),e.b(``\n``+i),e.b('    <path d="M6 5H2v-1h4v` &&
             `1zM2 8h7v-1H2v1z m0 2h7v-1H2v1z m0 2h7v-1H2v1z m10-7.5v9.5c0 0.55-0.45 1-1 1H1c-0.55 0-1-0.45-1-1V2c0-0.55 0.45-1 1-1h7.5l3.5 3.5z m-1 0.5L8 2H1v12h10V5z"></path>'),e.b(``\n``+i),e.b("</svg>"),e.fl()}` &&
             `,partials:{},subs:{}});U["icon-file"]=B(()=>{let t="";return t+=``<svg aria-hidden="true" class="d2h-icon" height="16" version="1.1" viewBox="0 0 12 16" width="12">\n    <path d="M6 5H2v-1h4v1zM2 8h7v` &&
             `-1H2v1z m0 2h7v-1H2v1z m0 2h7v-1H2v1z m10-7.5v9.5c0 0.55-0.45 1-1 1H1c-0.55 0-1-0.45-1-1V2c0-0.55 0.45-1 1-1h7.5l3.5 3.5z m-1 0.5L8 2H1v12h10V5z"></path>\n</svg>``,t});I["line-by-line-file-diff"]=new ` &&
             `M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<div id="'),e.b(e.v(e.f("fileHtmlId",t,n,0))),e.b('" class="d2h-file-wrapper" data-lang="'),e.b(e.v(e.d("file.language",t,n`.
    result = result &&
             `,0))),e.b('">'),e.b(``\n``+i),e.b('    <div class="d2h-file-header">'),e.b(``\n``+i),e.b("    "),e.b(e.t(e.f("filePath",t,n,0))),e.b(``\n``+i),e.b("    </div>"),e.b(``\n``+i),e.b('    <div class="d2h-` &&
             `file-diff'),e.s(e.f("wrapLines",t,n,1),t,n,0,188,203,"{{ }}")&&(e.rs(t,n,function(s,l,r){r.b(" d2h-wrap-lines")}),t.pop()),e.b('">'),e.b(``\n``+i),e.b('        <div class="d2h-code-wrapper">'),e.b(``\` &&
             `n``+i),e.b('            <table class="d2h-diff-table">'),e.b(``\n``+i),e.b('                <tbody class="d2h-diff-tbody">'),e.b(``\n``+i),e.b("                "),e.b(e.t(e.f("diffs",t,n,0))),e.b(``\n` &&
             ```+i),e.b("                </tbody>"),e.b(``\n``+i),e.b("            </table>"),e.b(``\n``+i),e.b("        </div>"),e.b(``\n``+i),e.b("    </div>"),e.b(``\n``+i),e.b("</div>"),e.fl()},partials:{},subs` &&
             `:{}});U["line-by-line-file-diff"]=B(t=>{let n="";if(n+='<div id="',n+=P(T(t,"fileHtmlId")),n+='" class="d2h-file-wrapper" data-lang="',n+=P(te(t,["file","language"])),n+=``">\n    <div class="d2h-file` &&
             `-header">\n    ``,n+=j(T(t,"filePath")),n+=``\n    </div>\n    <div class="d2h-file-diff``,oe(T(t,"wrapLines"),t)){let i=ae(t);for(let e=0;e<(i?i.length:1);e++)i&&t.push(i[e]),n+=" d2h-wrap-lines",i&&` &&
             `t.pop();t.pop()}return n+=``">\n        <div class="d2h-code-wrapper">\n            <table class="d2h-diff-table">\n                <tbody class="d2h-diff-tbody">\n                ``,n+=j(T(t,"diffs")` &&
             `),n+=``\n                </tbody>\n            </table>\n        </div>\n    </div>\n</div>``,n});I["line-by-line-numbers"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),` &&
             `e.b('<div class="line-num1">'),e.b(e.v(e.f("oldNumber",t,n,0))),e.b("</div>"),e.b(``\n``+i),e.b('<div class="line-num2">'),e.b(e.v(e.f("newNumber",t,n,0))),e.b("</div>"),e.fl()},partials:{},subs:{}});` &&
             `U["line-by-line-numbers"]=B(t=>{let n="";return n+='<div class="line-num1">',n+=P(T(t,"oldNumber")),n+=``</div>\n<div class="line-num2">``,n+=P(T(t,"newNumber")),n+="</div>",n});I["side-by-side-file-d` &&
             `iff"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<div id="'),e.b(e.v(e.f("fileHtmlId",t,n,0))),e.b('" class="d2h-file-wrapper" data-lang="'),e.b(e.v(e.d("file.lan` &&
             `guage",t,n,0))),e.b('">'),e.b(``\n``+i),e.b('    <div class="d2h-file-header">'),e.b(``\n``+i),e.b("      "),e.b(e.t(e.f("filePath",t,n,0))),e.b(``\n``+i),e.b("    </div>"),e.b(``\n``+i),e.b('    <div` &&
             ` class="d2h-files-diff">'),e.b(``\n``+i),e.b('        <div class="d2h-file-side-diff">'),e.b(``\n``+i),e.b('            <div class="d2h-code-wrapper">'),e.b(``\n``+i),e.b('                <table class` &&
             `="d2h-diff-table">'),e.b(``\n``+i),e.b('                    <tbody class="d2h-diff-tbody">'),e.b(``\n``+i),e.b("                    "),e.b(e.t(e.d("diffs.left",t,n,0))),e.b(``\n``+i),e.b("            ` &&
             `        </tbody>"),e.b(``\n``+i),e.b("                </table>"),e.b(``\n``+i),e.b("            </div>"),e.b(``\n``+i),e.b("        </div>"),e.b(``\n``+i),e.b('        <div class="d2h-file-side-diff">` &&
             `'),e.b(``\n``+i),e.b('            <div class="d2h-code-wrapper">'),e.b(``\n``+i),e.b('                <table class="d2h-diff-table">'),e.b(``\n``+i),e.b('                    <tbody class="d2h-diff-tbo` &&
             `dy">'),e.b(``\n``+i),e.b("                    "),e.b(e.t(e.d("diffs.right",t,n,0))),e.b(``\n``+i),e.b("                    </tbody>"),e.b(``\n``+i),e.b("                </table>"),e.b(``\n``+i),e.b(" ` &&
             `           </div>"),e.b(``\n``+i),e.b("        </div>"),e.b(``\n``+i),e.b("    </div>"),e.b(``\n``+i),e.b("</div>"),e.fl()},partials:{},subs:{}});U["side-by-side-file-diff"]=B(t=>{let n="";return n+='` &&
             `<div id="',n+=P(T(t,"fileHtmlId")),n+='" class="d2h-file-wrapper" data-lang="',n+=P(te(t,["file","language"])),n+=``">\n    <div class="d2h-file-header">\n      ``,n+=j(T(t,"filePath")),n+=``\n    </d` &&
             `iv>\n    <div class="d2h-files-diff">\n        <div class="d2h-file-side-diff">\n            <div class="d2h-code-wrapper">\n                <table class="d2h-diff-table">\n                    <tbody ` &&
             `class="d2h-diff-tbody">\n                    ``,n+=j(te(t,["diffs","left"])),n+=``\n                    </tbody>\n                </table>\n            </div>\n        </div>\n        <div class="d2h-` &&
             `file-side-diff">\n            <div class="d2h-code-wrapper">\n                <table class="d2h-diff-table">\n                    <tbody class="d2h-diff-tbody">\n                    ``,n+=j(te(t,["dif` &&
             `fs","right"])),n+=``\n                    </tbody>\n                </table>\n            </div>\n        </div>\n    </div>\n</div>``,n});I["side-by-side-wrapped-file-diff"]=new M.default.Template({c` &&
             `ode:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<div id="'),e.b(e.v(e.f("fileHtmlId",t,n,0))),e.b('" class="d2h-file-wrapper" data-lang="'),e.b(e.v(e.d("file.language",t,n,0))),e.b('">'),e.b(` &&
             ```\n``+i),e.b('    <div class="d2h-file-header">'),e.b(``\n``+i),e.b("      "),e.b(e.t(e.f("filePath",t,n,0))),e.b(``\n``+i),e.b("    </div>"),e.b(``\n``+i),e.b('    <div class="d2h-files-diff d2h-wra` &&
             `p-lines">'),e.b(``\n``+i),e.b('        <div class="d2h-code-wrapper">'),e.b(``\n``+i),e.b('            <table class="d2h-diff-table">'),e.b(``\n``+i),e.b("                <colgroup><col><col><col><col` &&
             `></colgroup>"),e.b(``\n``+i),e.b('                <tbody class="d2h-diff-tbody">'),e.b(``\n``+i),e.b("                "),e.b(e.t(e.d("diffs.left",t,n,0))),e.b(``\n``+i),e.b("                </tbody>")` &&
             `,e.b(``\n``+i),e.b("            </table>"),e.b(``\n``+i),e.b("        </div>"),e.b(``\n``+i),e.b("    </div>"),e.b(``\n``+i),e.b("</div>"),e.fl()},partials:{},subs:{}});U["side-by-side-wrapped-file-di` &&
             `ff"]=B(t=>{let n="";return n+='<div id="',n+=P(T(t,"fileHtmlId")),n+='" class="d2h-file-wrapper" data-lang="',n+=P(te(t,["file","language"])),n+=``">\n    <div class="d2h-file-header">\n      ``,n+=j(` &&
             `T(t,"filePath")),n+=``\n    </div>\n    <div class="d2h-files-diff d2h-wrap-lines">\n        <div class="d2h-code-wrapper">\n            <table class="d2h-diff-table">\n                <colgroup><col>` &&
             `<col><col><col></colgroup>\n                <tbody class="d2h-diff-tbody">\n                ``,n+=j(te(t,["diffs","left"])),n+=``\n                </tbody>\n            </table>\n        </div>\n    <` &&
             `/div>\n</div>``,n});I["side-by-side-wrapped-info"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b("<tr>"),e.b(``\n``+i),e.b('    <td colspan="4" class="d2h-info">'),e.` &&
             `b(``\n``+i),e.b('        <div class="d2h-code-side-line">'),e.s(e.f("content",t,n,1),t,n,0,95,108,"{{ }}")&&(e.rs(t,n,function(s,l,r){r.b(r.t(r.f("content",s,l,0)))}),t.pop()),e.s(e.f("content",t,n,1)` &&
             `,t,n,1,0,0,"")||e.b("&nbsp;"),e.b("</div>"),e.b(``\n``+i),e.b("    </td>"),e.b(``\n``+i),e.b("</tr>"),e.fl()},partials:{},subs:{}});U["side-by-side-wrapped-info"]=B(t=>{let n="";if(n+=``<tr>\n    <td ` &&
             `colspan="4" class="d2h-info">\n        <div class="d2h-code-side-line">``,oe(T(t,"content"),t)){let i=ae(t);for(let e=0;e<(i?i.length:1);e++)i&&t.push(i[e]),n+=j(T(t,"content")),i&&t.pop();t.pop()}ret` &&
             `urn he(T(t,"content"))||(n+="&nbsp;"),n+=``</div>\n    </td>\n</tr>``,n});I["side-by-side-wrapped-line"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b("<tr>"),e.b(``\` &&
             `n``+i),e.s(e.f("sides",t,n,1),t,n,0,19,421,"{{ }}")&&(e.rs(t,n,function(s,l,r){r.b('    <td class="'),r.b(r.v(r.f("lineClass",s,l,0))),r.b(" "),r.b(r.v(r.f("type",s,l,0))),r.b('">'),r.b(``\n``+i),r.b(` &&
             `"      "),r.b(r.t(r.f("lineNumber",s,l,0))),r.b(``\n``+i),r.b("    </td>"),r.b(``\n``+i),r.b('    <td class="'),r.b(r.v(r.f("type",s,l,0))),r.b('">'),r.b(``\n``+i),r.b('        <div class="'),r.b(r.v(` &&
             `r.f("contentClass",s,l,0))),r.b('">'),r.b(``\n``+i),r.b('            <span class="d2h-code-line-prefix">'),r.s(r.f("prefix",s,l,1),s,l,0,216,228,"{{ }}")&&(r.rs(s,l,function(f,a,o){o.b(o.t(o.f("prefix` &&
             `",f,a,0)))}),s.pop()),r.s(r.f("prefix",s,l,1),s,l,1,0,0,"")||r.b("&nbsp;"),r.b("</span>"),r.b(``\n``+i),r.b('            <span class="d2h-code-line-ctn">'),r.s(r.f("content",s,l,1),s,l,0,331,344,"{{ }` &&
             `}")&&(r.rs(s,l,function(f,a,o){o.b(o.t(o.f("content",f,a,0)))}),s.pop()),r.s(r.f("content",s,l,1),s,l,1,0,0,"")||r.b("<br>"),r.b("</span>"),r.b(``\n``+i),r.b("        </div>"),r.b(``\n``+i),r.b("    <` &&
             `/td>"),r.b(``\n``+i)}),t.pop()),e.b("</tr>"),e.fl()},partials:{},subs:{}});U["side-by-side-wrapped-line"]=B(t=>{let n="";if(n+=``<tr>\n``,oe(T(t,"sides"),t)){let i=ae(t);for(let e=0;e<(i?i.length:1);e` &&
             `++){if(i&&t.push(i[e]),n+='    <td class="',n+=P(T(t,"lineClass")),n+=" ",n+=P(T(t,"type")),n+=``">\n      ``,n+=j(T(t,"lineNumber")),n+=``\n    </td>\n    <td class="``,n+=P(T(t,"type")),n+=``">\n   ` &&
             `     <div class="``,n+=P(T(t,"contentClass")),n+=``">\n            <span class="d2h-code-line-prefix">``,oe(T(t,"prefix"),t)){let s=ae(t);for(let l=0;l<(s?s.length:1);l++)s&&t.push(s[l]),n+=j(T(t,"pre` &&
             `fix")),s&&t.pop();t.pop()}if(he(T(t,"prefix"))||(n+="&nbsp;"),n+=``</span>\n            <span class="d2h-code-line-ctn">``,oe(T(t,"content"),t)){let s=ae(t);for(let l=0;l<(s?s.length:1);l++)s&&t.push(` &&
             `s[l]),n+=j(T(t,"content")),s&&t.pop();t.pop()}he(T(t,"content"))||(n+="<br>"),n+=``</span>\n        </div>\n    </td>\n``,i&&t.pop()}t.pop()}return n+="</tr>",n});I["tag-file-added"]=new M.default.Tem` &&
             `plate({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<span class="d2h-tag d2h-added d2h-added-tag">ADDED</span>'),e.fl()},partials:{},subs:{}});U["tag-file-added"]=B(()=>{let t="";return t+` &&
             `='<span class="d2h-tag d2h-added d2h-added-tag">ADDED</span>',t});I["tag-file-changed"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<span class="d2h-tag d2h-change` &&
             `d d2h-changed-tag">CHANGED</span>'),e.fl()},partials:{},subs:{}});U["tag-file-changed"]=B(()=>{let t="";return t+='<span class="d2h-tag d2h-changed d2h-changed-tag">CHANGED</span>',t});I["tag-file-del` &&
             `eted"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""),e.b('<span class="d2h-tag d2h-deleted d2h-deleted-tag">DELETED</span>'),e.fl()},partials:{},subs:{}});U["tag-file-del` &&
             `eted"]=B(()=>{let t="";return t+='<span class="d2h-tag d2h-deleted d2h-deleted-tag">DELETED</span>',t});I["tag-file-renamed"]=new M.default.Template({code:function(t,n,i){var e=this;return e.b(i=i||""` &&
             `),e.b('<span class="d2h-tag d2h-moved d2h-moved-tag">RENAMED</span>'),e.fl()},partials:{},subs:{}});U["tag-file-renamed"]=B(()=>{let t="";return t+='<span class="d2h-tag d2h-moved d2h-moved-tag">RENAM` &&
             `ED</span>',t});var Ge=class{constructor({compiledTemplates:n={},rawTemplates:i={}}){let e=Object.entries(i).reduce((s,[l,r])=>{let f=kn.default.compile(r,{asString:!1});return Object.assign(Object.ass` &&
             `ign({},s),{[l]:f})},{});this.preCompiledTemplates=Object.assign(Object.assign(Object.assign({},I),n),e)}static compile(n){return kn.default.compile(n,{asString:!1})}render(n,i,e,s,l){var r;let f=this.` &&
             `templateKey(n,i);try{let a=this.preCompiledTemplates[f],o=a===I[f]&&!l?U[f]:void 0;return(r=o?.(e))!==null&&r!==void 0?r:a.render(e,s,l)}catch{throw new Error(``Could not find template to render '${f}` &&
             `'``)}}template(n,i){return this.preCompiledTemplates[this.templateKey(n,i)]}templateKey(n,i){return``${n}-${i}``}};var Lt=Object.assign(Object.assign(Object.assign({},Pn),In),{outputFormat:et.LINE_BY_` &&
             `LINE,drawFileList:!0});function Tt(t,n={}){return pn(t,Object.assign(Object.assign({},Lt),n))}function Et(t,n={}){let i=Object.assign(Object.assign({},Lt),n),e=typeof t=="string"?pn(t,i):t,s=new Ge(i)` &&
             `,{colorScheme:l}=i,r={colorScheme:l},f=i.drawFileList?new fn(s,r).render(e):"",a=i.outputFormat==="side-by-side"?new _e(s,i).render(e):new je(s,i).render(e);return f+a}return Bt(Ri)})();` && |\n|.

  ENDMETHOD.

ENDCLASS.
