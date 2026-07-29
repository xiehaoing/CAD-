;;; Combined single-load hatch manager. Generated from 填充管理器_OpenDCL.lsp + 填充数据_INI.lsp.
;;; APPLOAD this file only. HTML/ODCL/PNG/INI assets are still read from the same folder.

;;; OpenDCL + HTML hatch manager.
;;; Internal project namespace is HTML because it is based on the official HTML sample.

(vl-load-com)
(setq *tcgj-odcl-project* "C:\\@KC制图工具箱\\1.插件\\07_[填充工具集]\\填充管理器.odcl")
(if (not (boundp '*tcgj-png-dir*))
  (setq *tcgj-png-dir* "C:\\@KC制图工具箱\\3.填充"))
(setq *tcgj-html-page* "C:\\@KC制图工具箱\\1.插件\\07_[填充工具集]\\填充管理器.html")
(setq *tcgj-html-data* "C:\\@KC制图工具箱\\1.插件\\07_[填充工具集]\\填充管理器_data.js")
(setq *tcgj-html-runtime* (strcat (getenv "TEMP") "\\tcgj_hatch_manager.html"))
(setq *tcgj-source-lsp* "C:\\@KC制图工具箱\\1.插件\\07_[填充工具集].lsp")

(defun tcgj-load-source-hatch (/ result)
  (if (and (findfile *tcgj-source-lsp*) (not *tcgj-source-loaded*))
    (progn
      (setq result (vl-catch-all-apply 'load (list *tcgj-source-lsp*)))
      (if (vl-catch-all-error-p result)
        (princ (strcat "\n填充源程序加载失败: " (vl-catch-all-error-message result)))
        (setq *tcgj-source-loaded* T))))
  *tcgj-source-loaded*)
;;; The OpenDCL panel was split out from the original hatch tool file. When
;;; loaded by itself, keep enough shared tcgj-* helpers available so E2 can
;;; open the panel instead of failing on TCGJ-BASE-MENU.
(if (not (boundp '*tcgj-user-fills*)) (setq *tcgj-user-fills* nil))
(if (not (boundp '*tcgj-deleted-cmds*)) (setq *tcgj-deleted-cmds* nil))
(if (not (boundp '*tcgj-user-categories*)) (setq *tcgj-user-categories* nil))
(if (not (boundp '*tcgj-built-in-fills*)) (setq *tcgj-built-in-fills* nil))

(defun tcgj-left-of-slash (s / p)
  (setq p (vl-string-search "/" s))
  (if p (substr s 1 p) s))

(defun tcgj-deleted-p (cmd /)
  (member (strcase cmd) (mapcar 'strcase *tcgj-deleted-cmds*)))

(defun tcgj-remove-string-from-list (s lst / out)
  (setq out nil s (strcase s))
  (foreach x lst
    (if (/= (strcase x) s) (setq out (append out (list x)))))
  out)

(defun tcgj-remove-command-from-list (cmd lst / out)
  (setq out nil cmd (strcase cmd))
  (foreach item lst
    (if (/= (strcase (nth 2 item)) cmd) (setq out (append out (list item)))))
  out)

(defun tcgj-user-item-by-command (cmd / found)
  (setq cmd (strcase cmd))
  (foreach item *tcgj-user-fills*
    (if (= (strcase (nth 2 item)) cmd) (setq found item)))
  found)

(defun tcgj-custom-command-p (cmd /)
  (if (tcgj-user-item-by-command cmd) T nil))

(defun tcgj-menu-add-item (menu cat item / group row out added)
  (setq out nil added nil)
  (foreach group menu
    (if (= (car group) cat)
      (progn
        (setq row (if item (append group (list item)) group) added T)
        (setq out (append out (list row))))
      (setq out (append out (list group)))))
  (if added out (append out (list (if item (list cat item) (list cat))))))

(defun tcgj-item-sort-name (item / name)
  (setq name (tcgj-item-preview-name item))
  (if (= (type name) 'STR) name ""))

(defun tcgj-item-sort-number (item / s i ch digits)
  (setq s (tcgj-item-sort-name item)
        i 1
        digits "")
  (while (and (<= i (strlen s))
              (setq ch (substr s i 1))
              (wcmatch ch "#"))
    (setq digits (strcat digits ch)
          i (1+ i)))
  (if (/= digits "") (atoi digits) 999999))

(defun tcgj-item-less-p (a b / na nb sa sb)
  (setq na (tcgj-item-sort-number a)
        nb (tcgj-item-sort-number b)
        sa (tcgj-item-sort-name a)
        sb (tcgj-item-sort-name b))
  (if (= na nb) (< sa sb) (< na nb)))

(defun tcgj-grid-groups (menulist / out group)
  (setq out nil)
  (foreach group menulist
    (setq out (append out (list (cons (car group) (vl-sort (cdr group) 'tcgj-item-less-p))))))
  out)

(defun tcgj-item-preview-name (item / data)
  (setq data (nth 2 item))
  (cond
    ((and (listp data) (>= (length data) 2)) (nth 1 data))
    (T (tcgj-left-of-slash (car item)))))

(defun tcgj-parse-data-line (line / c n k pc pn pk rest)
  (if (and (vl-string-search "{c:'" line)
           (vl-string-search "',n:'" line)
           (vl-string-search "',k:'" line))
    (progn
      (setq pc (vl-string-search "{c:'" line)
            rest (substr line (+ pc 5))
            pn (vl-string-search "',n:'" rest)
            c (substr rest 1 pn)
            rest (substr rest (+ pn 6))
            pk (vl-string-search "',k:'" rest)
            n (substr rest 1 pk)
            rest (substr rest (+ pk 6))
            k (substr rest 1 (vl-string-search "'" rest)))
      (list c n k))))

(setq *tcgj-built-in-menu* nil)

(defun tcgj-base-menu (/ menu item)
  (tcgj-read-user-data)
  (setq menu nil)
  (foreach item *tcgj-built-in-fills*
    (setq menu
      (tcgj-menu-add-item menu (car item)
        (list (strcat (nth 1 item) "/" (nth 2 item)) (nth 2 item) item))))
  menu)


(setq *tcgj-built-in-scales* nil)

(defun tcgj-built-in-item-by-command (cmd / found group item)
  (foreach group (tcgj-base-menu)
    (foreach item (cdr group)
      (if (= (strcase (cadr item)) (strcase cmd)) (setq found item))))
  found)

(defun tcgj-run-built-in-hatch (cmd / item data label pat sc sc2 ang col lay)
  (tcgj-load-source-hatch)
  (tcgj-read-user-data)
  (setq item (tcgj-built-in-item-by-command cmd)
        data (if item (nth 2 item) nil))
  (if (and (listp data) (= (length data) 9))
    (progn
      (setq label (nth 1 data)
            pat (nth 3 data)
            sc (nth 4 data)
            sc2 (nth 5 data)
            ang (nth 6 data)
            col (nth 7 data)
            lay (nth 8 data))
      (tcgj-run-user-hatch (list "" label (strcase cmd) pat sc sc2 ang col lay)))
    (princ (strcat "\n未在INI中找到填充快捷键: " cmd))))
(defun tcgj-run-user-hatch (item / cat label cmd pat sc sc2 ang col lay)
  (tcgj-load-source-hatch)
  (setq cat (nth 0 item)
        label (nth 1 item)
        cmd (nth 2 item)
        pat (nth 3 item)
        sc (tcgj-get-real-text (nth 4 item) "1")
        sc2 (tcgj-get-real-text (nth 5 item) sc)
        ang (tcgj-get-real-text (nth 6 item) "0")
        col (tcgj-get-real-text (nth 7 item) "251")
        lay (nth 8 item))
  (setvar "cmdecho" 0)
  (setvar "hpassoc" 1)
  (setq zhta pat
        tc_name (if (and lay (/= (vl-string-trim " \t" lay) "")) lay (getvar "CLAYER"))
        tc_col col
        TGB_D sc
        TGB_J sc2
        zhjd ang)
  (if (member "XJ_NEW_TC" (atoms-family 1)) (XJ_NEW_TC))
  (if (member "TCGJ_D" (atoms-family 1)) (TCGJ_D) (setq zhbl TGB_D))
  (if (member "TCGJ_Z" (atoms-family 1))
    (while (TCGJ_z))
    (progn
      (command "-bhatch" "p" zhta zhbl zhjd "")
      (princ "\n请选择填充区域，跳过则拾取内部点：")
      (if (setq s1 (ssget))
        (command "bhatch" "s" s1 "" "")
        (command "bhatch" pause pause))))
  (princ))


(defun tcgj-dispatch-user-command (cmd / item)
  (tcgj-read-user-data)
  (setq item (tcgj-user-item-by-command cmd))
  (if item
    (tcgj-run-user-hatch item)
    (tcgj-run-built-in-hatch cmd))
  (princ))

(defun tcgj-register-user-command (cmd / expr)
  (if (and cmd (/= cmd ""))
    (progn
      (setq expr (read (strcat "(defun C:" (strcase cmd) " () (tcgj-dispatch-user-command \"" (strcase cmd) "\"))")))
      (eval expr)))
  (princ))

(defun tcgj-register-user-commands (/ item)
  (tcgj-read-user-data)
  (foreach item *tcgj-user-fills*
    (tcgj-register-user-command (nth 2 item)))
  (princ))
(defun tcgj-send-command (cmd / item sym)
  (tcgj-load-source-hatch)
  (tcgj-read-user-data)
  (setq item (tcgj-user-item-by-command cmd)
        sym (read (strcat "C:" (strcase cmd))))
  (cond
    (item (tcgj-run-user-hatch item))
    ((member (strcat "C:" (strcase cmd)) (atoms-family 1)) (eval (list sym)))
    ((and cmd (/= cmd "")) (tcgj-run-built-in-hatch cmd)))
  (princ))

;;; ---- Inlined from 填充数据_INI.lsp ----
;;; INI persistence layer for hatch manager.
;;; Loaded before custom commands are registered.

(setq *tcgj-ini-file* "C:\\@KC制图工具箱\\1.插件\\07_[填充工具集]\\填充管理器.ini")
(if (not (boundp '*tcgj-png-dir*))
  (setq *tcgj-png-dir* "C:\\@KC制图工具箱\\3.填充"))
(if (not (boundp '*tcgj-category-aliases*)) (setq *tcgj-category-aliases* nil))
(if (not (boundp '*tcgj-user-categories*)) (setq *tcgj-user-categories* nil))
(if (not (boundp '*tcgj-built-in-fills*)) (setq *tcgj-built-in-fills* nil))

(defun tcgj-ini-replace-all (text old new / pos)
  (while (setq pos (vl-string-search old text))
    (setq text (strcat (substr text 1 pos) new (substr text (+ pos (strlen old) 1)))))
  text)

(defun tcgj-ini-value (v /)
  (cond ((null v) "") ((numberp v) (vl-princ-to-string v)) (T v)))

(defun tcgj-ini-escape (s /)
  (setq s (tcgj-ini-value s))
  (setq s (tcgj-ini-replace-all s "%" "%25"))
  (setq s (tcgj-ini-replace-all s "|" "%7C"))
  s)

(defun tcgj-ini-unescape (s /)
  (setq s (tcgj-ini-replace-all s "%7C" "|"))
  (setq s (tcgj-ini-replace-all s "%25" "%"))
  s)

(defun tcgj-ini-split (s sep / p n out)
  (setq n (strlen sep) out nil)
  (while (setq p (vl-string-search sep s))
    (setq out (append out (list (substr s 1 p))))
    (setq s (substr s (+ p n 1))))
  (append out (list s)))

(defun tcgj-ini-after-equals (line / p)
  (setq p (vl-string-search "=" line))
  (if p (substr line (+ p 2)) ""))

(defun tcgj-data-file (/) *tcgj-ini-file*)

;;; Keep INI writes safe in the standalone build. Built-in fills are loaded
;;; from [BuiltInFills]; an empty/missing section is represented by NIL.
(defun tcgj-ensure-built-in-fills (/)
  (if (not (listp *tcgj-built-in-fills*))
    (setq *tcgj-built-in-fills* nil))
  *tcgj-built-in-fills*)

(defun tcgj-write-user-data (/ fp item vals i cmd)
  (tcgj-ensure-built-in-fills)
  (setq fp (open *tcgj-ini-file* "w"))
  (if fp
    (progn
      (write-line "; Hatch Manager Data - generated automatically" fp)
      (write-line "[Settings]" fp)
      (write-line (strcat "PreviewPath=" (tcgj-ini-escape *tcgj-png-dir*)) fp)
      (write-line "" fp)
      (write-line "[BuiltInFills]" fp)
      (write-line (strcat "Count=" (itoa (length *tcgj-built-in-fills*))) fp)
      (setq i 1)
      (foreach item *tcgj-built-in-fills*
        (setq vals (mapcar 'tcgj-ini-escape item))
        (write-line
          (strcat "Item" (itoa i) "="
                  (nth 0 vals) "|" (nth 1 vals) "|" (nth 2 vals) "|"
                  (nth 3 vals) "|" (nth 4 vals) "|" (nth 5 vals) "|"
                  (nth 6 vals) "|" (nth 7 vals) "|" (nth 8 vals)) fp)
        (setq i (1+ i)))
      (write-line "" fp)
      (write-line "[UserFills]" fp)
      (write-line (strcat "Count=" (itoa (length *tcgj-user-fills*))) fp)
      (setq i 1)
      (foreach item *tcgj-user-fills*
        (setq vals (mapcar 'tcgj-ini-escape item))
        (write-line
          (strcat "Item" (itoa i) "="
                  (nth 0 vals) "|" (nth 1 vals) "|" (nth 2 vals) "|"
                  (nth 3 vals) "|" (nth 4 vals) "|" (nth 5 vals) "|"
                  (nth 6 vals) "|" (nth 7 vals) "|" (nth 8 vals)) fp)
        (setq i (1+ i)))
      (write-line "" fp)
      (write-line "[Deleted]" fp)
      (write-line (strcat "Count=" (itoa (length *tcgj-deleted-cmds*))) fp)
      (setq i 1)
      (foreach cmd *tcgj-deleted-cmds*
        (write-line (strcat "Item" (itoa i) "=" (tcgj-ini-escape cmd)) fp)
        (setq i (1+ i)))
      (write-line "" fp)
      (write-line "[UserCategories]" fp)
      (write-line (strcat "Count=" (itoa (length *tcgj-user-categories*))) fp)
      (setq i 1)
      (foreach item *tcgj-user-categories*
        (write-line (strcat "Item" (itoa i) "=" (tcgj-ini-escape item)) fp)
        (setq i (1+ i)))
      (write-line "" fp)
      (write-line "[CategoryAliases]" fp)
      (write-line (strcat "Count=" (itoa (length *tcgj-category-aliases*))) fp)
      (setq i 1)
      (foreach item *tcgj-category-aliases*
        (write-line (strcat "Item" (itoa i) "="
                            (tcgj-ini-escape (car item)) "|"
                            (tcgj-ini-escape (cdr item))) fp)
        (setq i (1+ i)))
      (close fp)
      T)
    (progn (alert (strcat "无法写入填充数据文件：\n" *tcgj-ini-file*)) nil)))

(defun tcgj-read-user-data (/ fp line section val fields)
  (if (findfile *tcgj-ini-file*)
    (progn
      (setq *tcgj-user-fills* nil *tcgj-deleted-cmds* nil *tcgj-category-aliases* nil *tcgj-user-categories* nil *tcgj-built-in-fills* nil
            fp (open *tcgj-ini-file* "r") section "")
      (while (setq line (read-line fp))
        (setq line (vl-string-trim " \t" line))
        (cond
          ((= line "[BuiltInFills]") (setq section "builtin"))
          ((= line "[UserFills]") (setq section "fills"))
          ((= line "[Settings]") (setq section "settings"))
          ((= line "[Deleted]") (setq section "deleted"))
          ((= line "[CategoryAliases]") (setq section "aliases"))
          ((= line "[UserCategories]") (setq section "categories"))
          ((or (= line "") (= (substr line 1 1) ";")) nil)
          ((and (= section "settings") (wcmatch (strcase line) "PREVIEWPATH=*"))
            (setq val (tcgj-ini-unescape (tcgj-ini-after-equals line)))
            (if (/= (vl-string-trim " \t" val) "")
              (setq *tcgj-png-dir* (vl-string-right-trim "\\/" val))))
          ((and (wcmatch line "Item*=*") (= section "builtin"))
            (setq val (tcgj-ini-after-equals line)
                  fields (mapcar 'tcgj-ini-unescape (tcgj-ini-split val "|")))
            (if (= (length fields) 9)
              (setq *tcgj-built-in-fills* (append *tcgj-built-in-fills* (list fields)))))
          ((and (wcmatch line "Item*=*") (= section "fills"))
            (setq val (tcgj-ini-after-equals line)
                  fields (mapcar 'tcgj-ini-unescape (tcgj-ini-split val "|")))
            (if (= (length fields) 9)
              (setq *tcgj-user-fills* (append *tcgj-user-fills* (list fields)))))
          ((and (wcmatch line "Item*=*") (= section "categories"))
            (setq val (tcgj-ini-unescape (tcgj-ini-after-equals line)))
            (if (/= val "")
              (setq *tcgj-user-categories* (append *tcgj-user-categories* (list val)))))
          ((and (wcmatch line "Item*=*") (= section "deleted"))
            (setq val (tcgj-ini-unescape (tcgj-ini-after-equals line)))
            (if (/= val "")
              (setq *tcgj-deleted-cmds* (append *tcgj-deleted-cmds* (list val)))))
          ((and (wcmatch line "Item*=*") (= section "aliases"))
            (setq fields (mapcar 'tcgj-ini-unescape
                           (tcgj-ini-split (tcgj-ini-after-equals line) "|")))
            (if (= (length fields) 2)
              (setq *tcgj-category-aliases*
                (append *tcgj-category-aliases* (list (cons (car fields) (cadr fields)))))))))
      (close fp))
    ;; First run: migrate values that may have been loaded from the legacy _user.lsp.
    (tcgj-write-user-data))
  (setq *tcgj-data-loaded* T)
  (list *tcgj-user-fills* *tcgj-deleted-cmds* *tcgj-category-aliases*))

;;; Deleted command names hide built-in entries only. Custom entries are
;;; physically removed when deleted, so they remain visible even when they
;;; intentionally override a hidden built-in command with the same name.
(defun tcgj-panel-menu (base / group item row out)
  (tcgj-read-user-data)
  (setq out nil)
  (foreach group base
    (setq row (list (car group)))
    (foreach item (cdr group)
      (if (not (tcgj-deleted-p (cadr item)))
        (setq row (append row (list item)))))
    (if (> (length row) 1) (setq out (append out (list row)))))
  (foreach item *tcgj-user-categories*
    (setq out (tcgj-menu-add-item out item nil)))
  (foreach item *tcgj-user-fills*
    (setq out
      (tcgj-menu-add-item out (car item)
        (list (strcat (cadr item) "/" (caddr item)) (caddr item) item))))
  out)

(tcgj-read-user-data)

;;; ---- End inlined INI layer ----

(defun tcgj-category-alias (name / pair)
  (if (not (boundp '*tcgj-category-aliases*)) (setq *tcgj-category-aliases* nil))
  (setq pair (assoc name *tcgj-category-aliases*))
  (if pair (cdr pair) name))

;;; Override the standard category caption generator so INI aliases apply
;;; to built-in and custom categories alike.
(defun tcgj-grid-category-title (name index total / title)
  (setq title
    (cond
      ((= name "地面") "地面填充")
      ((= name "墙面")
        (if (> total 1) (strcat "墙面填充." (itoa index)) "墙面填充"))
      ((= name "顶面") "顶面填充")
      ((or (= name "其它") (= name "其他")) "其它填充")
      (T name)))
  (tcgj-category-alias title))

(defun tcgj-load-opendcl (/ ver arch file result)
  (if (member "DCL_GETVERSIONEX" (atoms-family 1))
    T
    (progn
      (setq ver (itoa (atoi (getvar "ACADVER")))
            arch (if (vl-string-search "64" (getenv "PROCESSOR_ARCHITECTURE")) "x64." "")
            file (strcat "C:\\@KC制图工具箱\\1.插件\\OpenDCL." arch ver ".arx"))
      (if (findfile file)
        (progn
          (setq result (vl-catch-all-apply 'arxload (list file)))
          (if (vl-catch-all-error-p result)
            (progn (princ (strcat "\nOpenDCL加载失败: " (vl-catch-all-error-message result))) nil)
            T))
        (progn (princ (strcat "\n未找到OpenDCL运行库: " file)) nil)))))

(defun tcgj-html-replace-all (text old new / pos)
  (while (setq pos (vl-string-search old text))
    (setq text (strcat (substr text 1 pos) new (substr text (+ pos (strlen old) 1)))))
  text)

(defun tcgj-html-escape (s /)
  (setq s (if s s ""))
  (setq s (tcgj-html-replace-all s "&" "&amp;"))
  (setq s (tcgj-html-replace-all s "<" "&lt;"))
  (setq s (tcgj-html-replace-all s ">" "&gt;"))
  (setq s (tcgj-html-replace-all s "\"" "&quot;"))
  s)

(defun tcgj-js-escape (s /)
  (setq s (if s s ""))
  (setq s (tcgj-html-replace-all s "\\" "\\\\"))
  (setq s (tcgj-html-replace-all s "'" "\\'"))
  s)

(defun tcgj-html-file-url (name / path)
  (setq path (strcat *tcgj-png-dir* "\\" name ".png"))
  (setq path (tcgj-html-replace-all path "\\" "/"))
  (strcat "file:///" path))

(defun tcgj-odcl-inline-html (/ in out data line)
  (setq in (open *tcgj-html-page* "r")
        data (open *tcgj-html-data* "r")
        out (open *tcgj-html-runtime* "w"))
  (if (and in data out)
    (progn
      (while (setq line (read-line in))
        (if (vl-string-search "<script src=" line)
          (progn
            (write-line "<script>" out)
            (while (setq line (read-line data)) (write-line line out))
            (write-line "</script>" out))
          (write-line line out)))
      (close in) (close data) (close out)
      *tcgj-html-runtime*)
    (progn
      (if in (close in))
      (if data (close data))
      (if out (close out))
      *tcgj-html-page*)))
(defun tcgj-odcl-write-html (menulist / fp groups group item first cat name cmd img)
  (setq groups (tcgj-grid-groups menulist)
        fp (open *tcgj-html-data* "w"))
  (write-line "var C=[" fp)
  (setq first T)
  (foreach group groups
    (if first (setq first nil) (write-line "," fp))
    (write-line (strcat "'" (tcgj-js-escape (car group)) "'") fp))
  (write-line "];" fp)
  (write-line "var D=[" fp)
  (setq first T)
  (foreach group groups
    (setq cat (car group))
    (foreach item (cdr group)
      (setq name (tcgj-left-of-slash (car item))
            cmd (cadr item)
            img (tcgj-html-file-url (tcgj-item-preview-name item)))
      (if first (setq first nil) (write-line "," fp))
      (write-line
        (strcat "{c:'" (tcgj-js-escape cat) "',n:'" (tcgj-js-escape name)
                "',k:'" (tcgj-js-escape cmd) "',i:'" (tcgj-js-escape img) "'}") fp)))
  (write-line "];" fp)
  (close fp)
  (tcgj-odcl-inline-html))

(defun tcgj-url-param (url key / marker p rest e)
  (setq marker (strcat key "=") p (vl-string-search marker url))
  (if p
    (progn
      (setq rest (substr url (+ p (strlen marker) 1))
            e (vl-string-search "&" rest))
      (if e (substr rest 1 e) rest))))

(defun tcgj-odcl-hide-sample-controls (/ name sym result)
  (foreach name (atoms-family 1)
    (if (and (wcmatch (strcase name) "HTML/DCL1/*,HTML_DCL1_*")
             (not (member (strcase name) '("HTML/DCL1/HTML" "HTML_DCL1_HTML"))))
      (progn
        (setq sym (read name))
        (if (boundp sym)
          (setq result
            (vl-catch-all-apply 'dcl-Control-SetVisible (list (eval sym) nil)))))))
  (princ))

(defun c:HTML/Dcl1#OnInitialize (/)
  (tcgj-odcl-hide-sample-controls)
  (dcl-Form-SetTitleBarText HTML/Dcl1 "自定义填充管理器  by:XIEHAO  2026七月更新")
  (dcl-Form-SetPos HTML/Dcl1 80 60 1000 760)
  (dcl-Control-SetLeft HTML/Dcl1/Html 0)
  (dcl-Control-SetTop HTML/Dcl1/Html 0)
  (dcl-Control-SetWidth HTML/Dcl1/Html 980)
  (dcl-Control-SetHeight HTML/Dcl1/Html 720)
  (dcl-Html-Navigate HTML/Dcl1/Html *tcgj-odcl-html*)
  (princ))

(defun c:HTML/Dcl1/Html#OnNavigationComplete (sUrl / action cmd idx)
  (if (vl-string-search "tcgj=" sUrl)
    (progn
      (setq action (tcgj-url-param sUrl "tcgj")
            cmd (tcgj-url-param sUrl "cmd")
            idx (tcgj-url-param sUrl "idx"))
      (cond
        ((= action "use") (setq *tcgj-odcl-result* (list 1 cmd)))
        ((= action "add") (setq *tcgj-odcl-result* '(2)))
        ((= action "del") (setq *tcgj-odcl-result* (list 3 cmd)))
        ((= action "modify") (setq *tcgj-odcl-result* (list 5 cmd)))
        ((= action "tool") (setq *tcgj-odcl-result* (list 1 cmd)))
        ((= action "pickdir") (setq *tcgj-odcl-result* '(9)))
        ((= action "opendir") (setq *tcgj-odcl-result* '(10)))
        ((= action "categoryadd") (setq *tcgj-odcl-result* '(8)))
        ((= action "category")
          (setq *tcgj-odcl-result* (list 6 (if idx (atoi idx) 0))))
        ((= action "categorydel")
          (setq *tcgj-odcl-result* (list 7 (if idx (atoi idx) 0)))))
      (dcl-Form-Close HTML/Dcl1)))
  (princ))

(defun tcgj-write-dcl (lines / f fp)
  (setq f (vl-filename-mktemp "tcgj_dialog.dcl"))
  (setq fp (open f "w"))
  (if fp
    (progn
      (foreach line lines (write-line line fp))
      (close fp)
      f)
    nil))

(defun tcgj-get-real-text (s default / v)
  (setq v (vl-string-trim " \t" (if s s "")))
  (if (= v "") default v))

(defun tcgj-category-list (/ cats item cat)
  (setq cats nil)
  (foreach item *tcgj-built-in-fills*
    (setq cat (car item))
    (if (and (= (type cat) 'STR) (/= cat "") (not (member cat cats)))
      (setq cats (append cats (list cat)))))
  (foreach cat *tcgj-user-categories*
    (if (and (= (type cat) 'STR) (/= cat "") (not (member cat cats)))
      (setq cats (append cats (list cat)))))
  (foreach item *tcgj-user-fills*
    (setq cat (car item))
    (if (and (= (type cat) 'STR) (/= cat "") (not (member cat cats)))
      (setq cats (append cats (list cat)))))
  (if cats cats (list "自定义")))

(defun tcgj-category-index (cat cats / i found)
  (setq i 0 found nil)
  (foreach item cats
    (if (= item cat) (setq found i))
    (setq i (1+ i)))
  (if found found 0))

(defun tcgj-selected-category (/ idx)
  (setq idx (atoi (get_tile "cat")))
  (if (and (listp *tcgj-edit-categories*) (nth idx *tcgj-edit-categories*))
    (nth idx *tcgj-edit-categories*)
    "自定义"))
(defun tcgj-add-dialog-accept (/)
  (setq *tcgj-add-result*
    (list
      (tcgj-selected-category)
      (vl-string-trim " \t" (get_tile "label"))
      (strcase (vl-string-trim " \t" (get_tile "cmd")))
      (vl-string-trim " \t" (get_tile "pat"))
      (vl-string-trim " \t" (get_tile "sc"))
      (vl-string-trim " \t" (get_tile "sc2"))
      (vl-string-trim " \t" (get_tile "ang"))
      (vl-string-trim " \t" (get_tile "col"))
      (vl-string-trim " \t" (get_tile "lay"))))
  (done_dialog 1))



(defun c:TCADD (/ vals cat label cmd pat sc sc2 ang col lay item)
  (tcgj-read-user-data)
  (setq vals (tcgj-edit-dialog (list "自定义" "自定义填充" "" "" "1" "1" "0" "251" "")))
  (if vals
    (progn
      (setq cat (car vals) label (cadr vals) cmd (strcase (caddr vals))
            pat (nth 3 vals) sc (tcgj-get-real-text (nth 4 vals) "1")
            sc2 (tcgj-get-real-text (nth 5 vals) sc)
            ang (tcgj-get-real-text (nth 6 vals) "0")
            col (nth 7 vals) lay (nth 8 vals))
      (if (= cat "") (setq cat "自定义"))
      (if (= label "") (setq label "自定义填充"))
      (if (= pat "") (setq pat label))
      (if (= col "") (setq col "251"))
      (cond
        ((= cmd "") (alert "快捷键不能为空。"))
        ((or (tcgj-custom-command-p cmd) (member (strcat "C:" cmd) (atoms-family 1)))
          (alert "快捷键已经存在，请换一个快捷键。"))
        (T
          (setq item (list cat label cmd pat sc sc2 ang col lay))
          (setq *tcgj-user-fills* (append *tcgj-user-fills* (list item)))
          (tcgj-write-user-data)
          (tcgj-register-user-command cmd)
          (princ (strcat "\n已新增填充: " label "/" cmd))))))
  (princ))

(defun tcgj-command-input-dialog (title label / f d r)
  (setq *tcgj-command-input* nil)
  (setq f (tcgj-write-dcl
    (list
      (strcat "tcgj_cmd:dialog{label=\"" title "\";")
      (strcat ":edit_box{label=\"" label "\";key=\"cmd\";edit_width=18;}")
      ":row{alignment=centered;:button{label=\"确定\";key=\"accept\";is_default=true;}:button{label=\"取消\";key=\"cancel\";is_cancel=true;}}}")))
  (setq d (load_dialog f))
  (if (and (> d 0) (new_dialog "tcgj_cmd" d))
    (progn
      (action_tile "accept" "(setq *tcgj-command-input* (strcase (vl-string-trim \" \\t\" (get_tile \"cmd\"))))(done_dialog 1)")
      (setq r (start_dialog))))
  (if (> d 0) (unload_dialog d))
  (if f (vl-file-delete f))
  (if (= r 1) *tcgj-command-input* nil))

(defun c:TCDEL (/ cmd)
  (tcgj-read-user-data)
  (setq cmd (cadr *tcgj-odcl-result*))
  (if (and cmd (/= cmd ""))
    (progn
      (setq *tcgj-user-fills* (tcgj-remove-command-from-list cmd *tcgj-user-fills*))
      (if (not (tcgj-deleted-p cmd))
        (setq *tcgj-deleted-cmds* (append *tcgj-deleted-cmds* (list cmd))))
      (tcgj-write-user-data)
      (princ (strcat "\n已删除/隐藏填充: " cmd)))
    (alert "请先在面板中选择要删除的填充。"))
  (princ))

(defun tcgj-category-dialog (current / f d r value)
  (setq *tcgj-category-result* nil
        f (tcgj-write-dcl
            (list
              "tcgj_cat_edit:dialog{label=\"修改分类名称\";"
              ":edit_box{label=\"分类名称\";key=\"name\";edit_width=28;}"
              ":row{alignment=centered;:button{label=\"保存\";key=\"accept\";is_default=true;}:button{label=\"取消\";key=\"cancel\";is_cancel=true;}}}")))
  (setq d (load_dialog f))
  (if (and (> d 0) (new_dialog "tcgj_cat_edit" d))
    (progn
      (set_tile "name" current)
      (action_tile "accept" "(setq *tcgj-category-result* (get_tile \"name\"))(done_dialog 1)")
      (setq r (start_dialog))))
  (if (> d 0) (unload_dialog d))
  (if f (vl-file-delete f))
  (if (= r 1) *tcgj-category-result* nil))

(defun tcgj-save-category-alias (current new / pair original p)
  (if (and new (/= (vl-string-trim " " new) ""))
    (progn
      (setq new (vl-string-trim " " new) pair nil)
      (foreach p *tcgj-category-aliases*
        (if (or (= (car p) current) (= (cdr p) current)) (setq pair p)))
      (setq original (if pair (car pair) current))
      (if pair
        (setq *tcgj-category-aliases*
          (subst (cons original new) pair *tcgj-category-aliases*))
        (setq *tcgj-category-aliases*
          (append *tcgj-category-aliases* (list (cons original new)))))
      (tcgj-write-user-data))))

(defun c:TCCATADD (/ name exists group)
  (tcgj-read-user-data)
  (setq name (tcgj-category-dialog "新分类"))
  (if (and name (/= (vl-string-trim " \t" name) ""))
    (progn
      (setq name (vl-string-trim " \t" name) exists nil)
      (foreach group (tcgj-panel-menu (tcgj-base-menu))
        (if (= (car group) name) (setq exists T)))
      (if exists
        (alert "分类名称已经存在。")
        (progn
          (setq *tcgj-user-categories* (append *tcgj-user-categories* (list name)))
          (tcgj-write-user-data)
          (princ (strcat "\n已新增分类: " name))))))
  (princ))
(defun tcgj-remove-category-aliases (cat / out p)
  (setq out nil)
  (foreach p *tcgj-category-aliases*
    (if (and (/= (car p) cat) (/= (cdr p) cat))
      (setq out (append out (list p)))))
  out)

(defun c:TCCATDEL (idx / groups current group item cmd kept)
  (tcgj-read-user-data)
  (setq groups (tcgj-grid-groups (tcgj-panel-menu (tcgj-base-menu)))
        current (car (nth idx groups)))
  (if current
    (progn
      (setq group (nth idx groups))
      (foreach item (cdr group)
        (setq cmd (cadr item))
        (if (not (tcgj-deleted-p cmd))
          (setq *tcgj-deleted-cmds* (append *tcgj-deleted-cmds* (list cmd)))))
      (setq kept nil)
      (foreach item *tcgj-user-fills*
        (if (/= (car item) current)
          (setq kept (append kept (list item)))))
      (setq *tcgj-user-fills* kept)
      (setq *tcgj-category-aliases* (tcgj-remove-category-aliases current))
      (setq *tcgj-user-categories* (tcgj-remove-string-from-list current *tcgj-user-categories*))
      (tcgj-write-user-data)
      (princ (strcat "\n已删除分类: " current))))
  (princ))
(defun c:TCCATEDIT (idx / groups current new)
  (tcgj-read-user-data)
  (setq groups (tcgj-grid-groups (tcgj-panel-menu (tcgj-base-menu)))
        current (car (nth idx groups)))
  (if current
    (progn
      (setq new (tcgj-category-dialog current))
      (if new (tcgj-save-category-alias current new))))
  (princ))

(defun tcgj-edit-value (v /)
  (cond ((null v) "") ((numberp v) (vl-princ-to-string v)) (T v)))

(defun tcgj-first-quoted-text (line / p q rest)
  (setq p (vl-string-search "\"" line))
  (if p
    (progn
      (setq rest (substr line (+ p 2))
            q (vl-string-search "\"" rest))
      (if q (substr rest 1 q)))))

(defun tcgj-source-command-param (cmd key / fp line up active value marker)
  (setq fp (open "C:\\@KC制图工具箱\\1.插件\\07_[填充工具集].lsp" "r")
        marker (strcat "(DEFUN C:" (strcase cmd))
        active nil value nil)
  (if fp
    (progn
      (while (and (not value) (setq line (read-line fp)))
        (setq up (strcase line))
        (cond
          ((vl-string-search marker up) (setq active T))
          ((and active (vl-string-search ";OVER DEFUN" up)) (setq active nil))
          ((and active (vl-string-search (strcat "(SETQ " (strcase key)) up))
            (setq value (tcgj-first-quoted-text line)))))
      (close fp)))
  value)

(defun tcgj-built-in-menu-item (cmd / group item found)
  (foreach group (tcgj-grid-groups (tcgj-base-menu))
    (foreach item (cdr group)
      (if (= (strcase (cadr item)) (strcase cmd)) (setq found item))))
  found)

(defun tcgj-built-in-edit-item (cmd / menu label cat pat sc sc2 ang col)
  (setq menu (tcgj-built-in-menu-item cmd))
  (if menu
    (progn
      (setq label (tcgj-left-of-slash (car menu))
            cat (nth 3 menu)
            pat (tcgj-source-command-param cmd "ZHTA")
            sc (tcgj-source-command-param cmd "TGB_D")
            sc2 (tcgj-source-command-param cmd "TGB_J")
            ang (tcgj-source-command-param cmd "ZHJD")
            col (tcgj-source-command-param cmd "TC_COL"))
      (list cat label (strcase cmd)
            (if pat pat label) (if sc sc "1") (if sc2 sc2 (if sc sc "1"))
            (if ang ang "0") (if col col "251") ""))))

(defun tcgj-edit-dialog (item / f d r cat-index)
  (setq *tcgj-add-result* nil)
  (setq f
    (tcgj-write-dcl
      (list
        "tcgj_edit:dialog{label=\"修改自定义填充\";"
        ":boxed_column{label=\"基础信息\";"
        ":popup_list{label=\"分类\";key=\"cat\";edit_width=24;}"
        ":edit_box{label=\"显示名称\";key=\"label\";edit_width=24;}"
        ":edit_box{label=\"快捷键\";key=\"cmd\";edit_width=12;}"
        ":edit_box{label=\"填充图案名称\";key=\"pat\";edit_width=24;}}"
        ":boxed_column{label=\"参数\";"
        ":edit_box{label=\"填充比例\";key=\"sc\";edit_width=12;}"
        ":edit_box{label=\"备用比例\";key=\"sc2\";edit_width=12;}"
        ":edit_box{label=\"角度\";key=\"ang\";edit_width=12;}"
        ":edit_box{label=\"图层颜色\";key=\"col\";edit_width=12;}"
        ":edit_box{label=\"图层名\";key=\"lay\";edit_width=24;}}"
        ":row{alignment=centered;:button{label=\"保存修改\";key=\"accept\";is_default=true;}:button{label=\"取消\";key=\"cancel\";is_cancel=true;}}}"
      )))
  (setq d (load_dialog f))
  (if (and (> d 0) (new_dialog "tcgj_edit" d))
    (progn
      (setq *tcgj-edit-categories* (tcgj-category-list)
            cat-index (tcgj-category-index (tcgj-edit-value (nth 0 item)) *tcgj-edit-categories*))
      (start_list "cat")
      (mapcar 'add_list *tcgj-edit-categories*)
      (end_list)
      (set_tile "cat" (itoa cat-index))
      (set_tile "label" (tcgj-edit-value (nth 1 item)))
      (set_tile "cmd" (tcgj-edit-value (nth 2 item)))
      (set_tile "pat" (tcgj-edit-value (nth 3 item)))
      (set_tile "sc" (tcgj-edit-value (nth 4 item)))
      (set_tile "sc2" (tcgj-edit-value (nth 5 item)))
      (set_tile "ang" (tcgj-edit-value (nth 6 item)))
      (set_tile "col" (tcgj-edit-value (nth 7 item)))
      (set_tile "lay" (tcgj-edit-value (nth 8 item)))
      (action_tile "accept" "(tcgj-add-dialog-accept)")
      (setq r (start_dialog))))
  (if (> d 0) (unload_dialog d))
  (if f (vl-file-delete f))
  (if (= r 1) *tcgj-add-result* nil))

(defun tcgj-save-edited-item (oldcmd vals / cat label cmd pat sc sc2 ang col lay conflict item)
  (setq cat (car vals) label (cadr vals) cmd (strcase (caddr vals))
        pat (nth 3 vals) sc (tcgj-get-real-text (nth 4 vals) "1")
        sc2 (tcgj-get-real-text (nth 5 vals) sc)
        ang (tcgj-get-real-text (nth 6 vals) "0")
        col (nth 7 vals) lay (nth 8 vals))
  (if (= cat "") (setq cat "自定义"))
  (if (= label "") (setq label "自定义填充"))
  (if (= pat "") (setq pat label))
  (if (= col "") (setq col "251"))
  (setq conflict
    (and (/= cmd oldcmd)
         (or (tcgj-custom-command-p cmd)
             (member (strcat "C:" cmd) (atoms-family 1)))))
  (cond
    ((= cmd "") (alert "快捷键不能为空。"))
    (conflict (alert "新快捷键已经存在，请换一个快捷键。"))
    (T
      (setq *tcgj-user-fills* (tcgj-remove-command-from-list oldcmd *tcgj-user-fills*))
      (if *tcgj-edit-built-in*
        (if (not (tcgj-deleted-p oldcmd))
          (setq *tcgj-deleted-cmds* (append *tcgj-deleted-cmds* (list oldcmd)))))
      (setq item (list cat label cmd pat sc sc2 ang col lay))
      (setq *tcgj-user-fills* (append *tcgj-user-fills* (list item)))
      (tcgj-write-user-data)
      (tcgj-register-user-command cmd)
      (princ (strcat "\n已修改填充: " label "/" cmd)))))

(defun c:TCEDIT (cmd / item vals)
  (tcgj-read-user-data)
  (setq *tcgj-edit-built-in* nil
        item (tcgj-user-item-by-command cmd))
  (if (not item)
    (progn
      (setq item (tcgj-built-in-edit-item cmd))
      (if item (setq *tcgj-edit-built-in* T))))
  (if item
    (progn
      (setq vals (tcgj-edit-dialog item))
      (if vals (tcgj-save-edited-item cmd vals)))
    (alert "没有找到该填充的可编辑参数。"))
  (setq *tcgj-edit-built-in* nil)
  (princ))


(defun tcgj-browse-folder (msg start / sh folder self path)
  (vl-load-com)
  (setq sh (vlax-create-object "Shell.Application"))
  (if sh
    (progn
      (setq folder (vlax-invoke-method sh 'BrowseForFolder 0 msg 65 17))
      (if folder
        (progn
          (setq self (vlax-get-property folder 'Self)
                path (vlax-get-property self 'Path))
          (vlax-release-object self)
          (vlax-release-object folder)))
      (vlax-release-object sh)))
  path)

(defun c:TCPICKDIR (/ dir)
  (tcgj-read-user-data)
  (setq dir (tcgj-browse-folder "请选择填充缩略图PNG目录" *tcgj-png-dir*))
  (if (and dir (/= (vl-string-trim " \t" dir) ""))
    (progn
      (setq *tcgj-png-dir* (vl-string-right-trim "\\/" dir))
      (tcgj-write-user-data)
      (princ (strcat "\n填充缩略图目录已保存: " *tcgj-png-dir*))))
  (princ))

(defun tcgj-dir-exists-p (path / probe)
  (and path
       (/= (vl-string-trim " \t" path) "")
       (setq probe (vl-directory-files path nil -1))))

(defun tcgj-ensure-preview-dir (/)
  (tcgj-read-user-data)
  (if (not (tcgj-dir-exists-p *tcgj-png-dir*))
    (c:TCPICKDIR))
  (princ))

(defun c:TCOPENDIR (/ path)
  (tcgj-read-user-data)
  (setq path *tcgj-png-dir*)
  (if (and path (/= (vl-string-trim " \t" path) "") (tcgj-dir-exists-p path))
    (startapp "explorer.exe" path)
    (alert "填充目录不存在，请先选择默认填充目录。"))
  (princ))
(defun tcgj-odcl-dialog (menulist / loaded shown)
  (setq *tcgj-odcl-result* nil
        *tcgj-odcl-html* (tcgj-odcl-write-html menulist))
  (princ "\n[TCM-ODCL] 正在加载OpenDCL运行库……")
  (if (and (tcgj-load-opendcl) (findfile *tcgj-odcl-project*))
    (progn
      (setq loaded (vl-catch-all-apply 'dcl_Project_Load (list *tcgj-odcl-project* T)))
      (if (vl-catch-all-error-p loaded)
        (princ (strcat "\nOpenDCL工程加载失败: " (vl-catch-all-error-message loaded)))
        (progn
          (princ "\n[TCM-ODCL] 工程已加载，正在显示界面……")
          (setq shown (vl-catch-all-apply 'dcl_Form_Show (list HTML/Dcl1)))
          (if (vl-catch-all-error-p shown)
            (princ (strcat "\nOpenDCL界面显示失败: " (vl-catch-all-error-message shown))))))))
  *tcgj-odcl-result*)


;;; ---- Built-in bottom shortcut tools ----
(defun c:2E (/ ss n en)
  (setvar "CMDECHO" 0)
  (setq ss (ssget '((0 . "HATCH"))))
  (if ss
    (repeat (setq n (sslength ss))
      (setq en (ssname ss (setq n (1- n))))
      (command "HATCHEDIT" en "_DI")))
  (setvar "CMDECHO" 1)
  (princ))

(defun c:HS (/ C_SCALE DS ENT GR MPT OBJ P1 P3 SCREEN_H SCREEN_PT SS TEXT_DS loop scale_p)
  (vl-load-com)
  (vla-StartUndoMark (vla-get-activedocument (vlax-get-acad-object)))
  (defun viewpt (/ a b c d x)
    (setq b (getvar "viewsize")
          c (car (getvar "screensize"))
          d (cadr (getvar "screensize"))
          a (* b (/ c d))
          x (trans (getvar "viewctr") 1 2)
          c (trans (list (- (car x) (/ a 2.0)) (- (cadr x) (/ b 2.0)) 0.0) 2 1)
          d (trans (list (+ (car x) (/ a 2.0)) (+ (cadr x) (/ b 2.0)) 0.0) 2 1))
    (list c d))
  (if (and (setq ss (ssget ":S" '((0 . "HATCH"))))
           (setq ent (ssname ss 0))
           (car (list T (redraw ent 3))))
    (progn
      (setq obj (vlax-ename->vla-object ent)
            screen_pt (viewpt)
            screen_h (abs (- (cadr (cadr screen_pt)) (cadr (car screen_pt))))
            loop T)
      (vla-GetBoundingBox obj 'p1 'p3)
      (setq p1 (vlax-safearray->list p1)
            p3 (vlax-safearray->list p3)
            mpt (mapcar '(lambda (x y) (* (+ x y) 0.5)) p1 p3)
            c_scale (vla-get-patternscale obj)
            text_ds (vlax-ename->vla-object
              (entmakex (list '(0 . "TEXT") (cons 62 4)
                (cons 1 (strcat "当前比例为: " (rtos c_scale 2)))
                (cons 10 mpt) (cons 40 (* screen_h 0.04))))))
      (prompt "\n移动鼠标或输入S比例数字(如s100):")
      (while (and loop
                  (setq gr (grread T 15 0))
                  (not (or (= (car gr) 3) (= (car gr) 25) (= (car gr) 11)
                           (equal gr '(2 13)) (equal gr '(2 32)))))
        (cond
          ((= (car gr) 5)
            (setq p1 (cadr gr))
            (if (> (setq ds (distance mpt p1)) 0)
              (vla-put-patternscale obj (* ds 0.1)))
            (setq screen_pt (viewpt)
                  screen_h (abs (- (cadr (cadr screen_pt)) (cadr (car screen_pt)))))
            (vla-put-insertionpoint text_ds (vlax-3d-point p1))
            (vla-put-height text_ds (* screen_h 0.04))
            (vla-put-textstring text_ds (strcat "当前比例为: " (rtos (* ds 0.1) 2)))
            (vla-update obj)
            (vla-update text_ds)
            (redraw)
            (grdraw mpt p1 1 3))
          ((equal gr '(2 115))
            (setq loop nil)
            (if (setq scale_p (getreal "\n输入比例:s"))
              (vla-put-patternscale obj scale_p)
              (vla-put-patternscale obj c_scale)))))
      (entmod (entget ent))
      (entmod (entget (vlax-vla-object->ename text_ds)))
      (if text_ds (vla-delete text_ds))
      (if text_ds (vlax-release-object text_ds))
      (if obj (vlax-release-object obj))))
  (vla-EndUndoMark (vla-get-activedocument (vlax-get-acad-object)))
  (redraw)
  (princ))

(defun c:TCBJ ()
  (command "-HATCHEDIT" (ssget '((0 . "HATCH"))) "B" "" "P" "" "Y")
  (princ))

(defun c:TCYD (/ pt)
  (if (setq pt (getpoint "\n指定的原点:"))
    (command "-HATCHEDIT" (ssget '((0 . "HATCH"))) "O" "S" pt "Y"))
  (princ))

(defun c:TCFK ()
  (command "-HATCHEDIT" (ssget '((0 . "HATCH"))) "H")
  (princ))

(defun c:TCG (/ ss i en ed state)
  (setq ss (ssget "X" '((0 . "HATCH"))))
  (if ss
    (progn
      (setq state (if (= *tcgj-hatch-hidden* T) 0 1)
            *tcgj-hatch-hidden* (= state 1)
            i 0)
      (while (< i (sslength ss))
        (setq en (ssname ss i)
              ed (entget en)
              ed (if (assoc 60 ed)
                   (subst (cons 60 state) (assoc 60 ed) ed)
                   (append ed (list (cons 60 state)))))
        (entmod ed)
        (setq i (1+ i)))))
  (princ))
;;; ---- End bottom shortcut tools ----
(tcgj-load-source-hatch)
(tcgj-register-user-commands)
(defun c:TCM (/ res done)
  (setq done nil)
  (while (not done)
    (setq res (tcgj-odcl-dialog (tcgj-panel-menu (tcgj-base-menu))))
    (cond
      ((not res) (setq done T))
      ((= (car res) 1) (tcgj-send-command (cadr res)) (setq done T))
      ((= (car res) 2) (c:TCADD))
      ((= (car res) 3) (c:TCDEL))
      ((= (car res) 5) (c:TCEDIT (cadr res)))
      ((= (car res) 6) (c:TCCATEDIT (cadr res)))
      ((= (car res) 7) (c:TCCATDEL (cadr res)))
      ((= (car res) 8) (c:TCCATADD))
      ((= (car res) 9) (c:TCPICKDIR))
      ((= (car res) 10) (c:TCOPENDIR))
      (T (setq done T))))
  (princ))

(defun c:E2 () (c:TCM))
(princ "\nOpenDCL hatch manager loaded. Command: E2 / TCM")
