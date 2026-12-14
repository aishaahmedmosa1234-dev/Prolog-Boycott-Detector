import os
import re
from concurrent.futures import ThreadPoolExecutor
 
import streamlit as st
from pyswip import Prolog
 
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
IMAGES_DIR = os.path.join(BASE_DIR, "images")
PL_FILE = os.path.join(BASE_DIR, "boycott.pl").replace("\\", "/")
 

class PrologBridge:
    def __init__(self, path):
        self._pool = ThreadPoolExecutor(max_workers=1)
        self._prolog = self._pool.submit(self._init, path).result()
 
    @staticmethod
    def _init(path):
        prolog = Prolog()
        prolog.consult(path)
        return prolog
 
    def query(self, text):
        return self._pool.submit(lambda: list(self._prolog.query(text))).result()
 
 
@st.cache_resource
def get_bridge():
    return PrologBridge(PL_FILE)
 
 
bridge = get_bridge()
 

def q(text):
    """Write text as a quoted Prolog atom."""
    s = str(text).replace("\\", "\\\\").replace("'", "\\'")
    return f"'{s}'"
 
 
def q_list(items):
    """Write a Python list as a Prolog list of atoms."""
    return "[" + ", ".join(q(i) for i in items) + "]"
 
 
def slug(text):
    """'Coca Cola' -> 'coca_cola' (a valid Prolog atom)."""
    s = re.sub(r"[^a-z0-9]+", "_", str(text).lower()).strip("_")
    return "p_" + s if s[:1].isdigit() else s
 
 
def succeeds(goal):
    """True if the Prolog goal succeeds."""
    return len(bridge.query(f"once({goal})")) > 0
 
 
def prolog_list(goal, var):
    """Run a goal that returns a list in variable `var`."""
    rows = bridge.query(goal)
    return [str(x) for x in rows[0][var]] if rows else []
 
 
def ids_of(predicate):
    return [str(r["P"]) for r in bridge.query(f"{predicate}(P)")]
 
 
def check_product(pid):
    rows = bridge.query(f"check_product({q(pid)}, S, A, I)")
    if not rows:
        return "unknown", [], "no_image.png"
    r = rows[0]
    return str(r["S"]), [str(a) for a in r["A"]], str(r["I"])
 
 
def alt_count(pid):
    rows = bridge.query(f"alternative_count({q(pid)}, C)")
    return int(rows[0]["C"]) if rows else 0
 
 
def product_info(pid):
    """Return (display name, image file) of a product."""
    n = bridge.query(f"display_name({q(pid)}, N)")
    f = bridge.query(f"image_of({q(pid)}, F)")
    return (
        str(n[0]["N"]) if n else pid,
        str(f[0]["F"]) if f else "no_image.png",
    )
 
 
def image_path(filename):
    path = os.path.join(IMAGES_DIR, filename)
    if not os.path.exists(path):
        path = os.path.join(IMAGES_DIR, "no_image.png")
    return path
 
 
def flash(kind, msg):
    """Show a message after the page refreshes (so lists are up to date)."""
    st.session_state["flash"] = (kind, msg)
    st.rerun()
 

st.set_page_config(page_title="Boycott Checker System", page_icon="🛒")
 
st.markdown(
    """
    <style>
    [data-testid="stSidebar"] { background-color: #556B2F; }
    [data-testid="stSidebar"] * { color: #F5F0E1 !important; }
    h1, h2, h3 { color: #3B4A1F; }
    </style>
    """,
    unsafe_allow_html=True,
)
 
if "flash" in st.session_state:
    kind, msg = st.session_state.pop("flash")
    getattr(st, kind)(msg)
 
st.sidebar.title(" System Mode")
role = st.sidebar.radio("Select Your Role:", ["User", "Admin"])
 
# Data from Prolog
products = [(str(r["P"]), str(r["N"]), str(r["C"]))
            for r in bridge.query("product(P, N, C)")]
names = {pid: name for pid, name, _ in products}
sorted_ids = prolog_list("sorted_products(L)", "L")     
categories = prolog_list("all_categories(L)", "L")
boycotted_ids = ids_of("is_boycotted")
safe_ids = ids_of("is_safe")
 
 
def label(pid):
    return names.get(pid, pid)
 

def show_result(pid):
    status, alts, img = check_product(pid)
    name = label(pid)
 
    if status == "boycotted":
        st.error(f" **{name}** is on the boycott list!")
        st.image(image_path(img), width=200)
        st.metric("Safe alternatives available", alt_count(pid))
 
        if alts:
            st.subheader(" Safe Alternatives")
            for start in range(0, len(alts), 4):
                cols = st.columns(4)
                for col, alt in zip(cols, alts[start:start + 4]):
                    alt_name, alt_img = product_info(alt)
                    with col:
                        st.image(image_path(alt_img), caption=alt_name, width=130)
        else:
            st.info("No alternatives are currently available for this product.")
 
    elif status == "safe":
        st.success(f" **{name}** is NOT boycotted (safe to use).")
        st.image(image_path(img), width=220)
 
    else:
        st.warning("This product is not found in the database.")
 
 
if role == "User":
    st.title(" Boycott Product Checker")
    st.write("Choose a product from the list to check if it is boycotted.")
 
    with st.form("search_form"):
        chosen = st.selectbox(
            "Product name",
            sorted_ids,
            index=None,
            format_func=label,
            placeholder="Choose a product ...",
        )
        submitted = st.form_submit_button("Check Product", type="primary")
 
    if submitted:
        if chosen is None:
            st.warning("Please choose a product first.")
        st.session_state["chosen"] = chosen
 
    if st.session_state.get("chosen"):
        show_result(st.session_state["chosen"])

else:
    st.title(" Admin Dashboard")
 
    action = st.selectbox(
        "Choose Admin Action",
        [
            "Add New Product",
            "Link Alternative to Boycotted Product",
            "Update Boycott Status",
            "Delete Product",
        ],
    )

    if action == "Add New Product":
        st.subheader(" Add a New Product")
 
        with st.form("add_form", clear_on_submit=True):
            name = st.text_input("Product name (English letters/numbers)")
            cat_choice = st.selectbox(
                "Category", categories or ["food", "drinks", "cleaning", "clothes"]
            )
            new_cat = st.text_input("...or type a new category (optional)")
            is_b = st.checkbox("This product is boycotted")
            replaces = st.multiselect(
                "If NOT boycotted: use it as an alternative to these boycotted products",
                boycotted_ids,
                format_func=label,
            )
            uploaded = st.file_uploader(
                "Product image (PNG/JPG)", type=["png", "jpg", "jpeg"]
            )
            submit = st.form_submit_button("Save Product", type="primary")
 
        if submit:
            name = name.strip()
            pid = slug(name)
 
            if not pid:
                flash("warning", "Please enter a product name using English letters or numbers.")
            elif succeeds(f"product_exists({q(pid)}, {q(name)})"):
                flash("error", f"**{name}** already exists in the database.")
            else:
                # save the image (if any)
                img_file = "no_image.png"
                if uploaded is not None:
                    ext = os.path.splitext(uploaded.name)[1].lower()
                    if ext not in (".png", ".jpg", ".jpeg"):
                        ext = ".png"
                    os.makedirs(IMAGES_DIR, exist_ok=True)
                    img_file = f"{pid}{ext}"
                    with open(os.path.join(IMAGES_DIR, img_file), "wb") as f:
                        f.write(uploaded.getbuffer())
 
                category = slug(new_cat) or cat_choice
                flag = "true" if is_b else "false"
                goal = (
                    f"add_product({q(pid)}, {q(name)}, {q(category)}, "
                    f"{flag}, {q(img_file)})"
                )
                if not succeeds(goal):
                    flash("error", "Could not save the product.")
                else:
                    linked = 0
                    if not is_b and replaces:
                        # Prolog links it to all chosen boycotted products
                        if succeeds(f"add_alternative_to_all({q(pid)}, {q_list(replaces)})"):
                            linked = len(replaces)
                    msg = f" **{name}** was added and saved."
                    if linked:
                        msg += f" Linked as an alternative to {linked} boycotted product(s)."
                    flash("success", msg)

    elif action == "Link Alternative to Boycotted Product":
        st.subheader(" Link an Alternative to a Boycotted Product")
 
        if not boycotted_ids or not safe_ids:
            st.warning("You need at least one boycotted and one safe product.")
        else:
            target = st.selectbox(
                "Boycotted product", boycotted_ids, format_func=label, key="link_target"
            )
            alt = st.selectbox(
                "Safe product to use as alternative",
                safe_ids,
                format_func=label,
                key="link_alt",
            )
 
            current = [label(a) for a in
                       prolog_list(f"safe_alternatives({q(target)}, L)", "L")]
            st.caption(
                "Current alternatives: " + (", ".join(current) if current else "none")
            )
 
            if st.button("Save Alternative Link", type="primary"):
                if succeeds(f"add_alternative({q(target)}, {q(alt)})"):
                    flash("success", f" **{label(alt)}** is now an alternative to **{label(target)}**.")
                else:
                    flash("warning", "This link already exists.")

    elif action == "Update Boycott Status":
        st.subheader(" Update Boycott Status")
 
        pid = st.selectbox(
            "Product", sorted_ids, format_func=label, key="upd_pid"
        )
        current = "Boycotted" if pid in boycotted_ids else "Not boycotted"
        st.info(f"Current status: **{current}**")
 
        new = st.radio(
            "New status",
            ["Boycotted", "Not boycotted"],
            index=1 if current == "Boycotted" else 0,
            key=f"status_{pid}",
        )
 
        if st.button("Update Status", type="primary"):
            if new == current:
                st.warning("The product already has this status.")
            else:
                flag = "true" if new == "Boycotted" else "false"
                if succeeds(f"set_boycott_status({q(pid)}, {flag})"):
                    flash("success", f"**{label(pid)}** is now: {new}.")
                else:
                    flash("error", "Could not update the status.")

    elif action == "Delete Product":
        st.subheader(" Delete a Product")
 
        pid = st.selectbox(
            "Product to delete", sorted_ids, format_func=label, key="del_pid"
        )
        del_img = st.checkbox("Also delete its image file")
        confirm = st.checkbox("I understand this cannot be undone")
 
        if st.button("Delete Product", type="primary", disabled=not confirm):
            name, img_file = product_info(pid)
            if succeeds(f"delete_product({q(pid)})"):
                if del_img and img_file != "no_image.png":
                    path = os.path.join(IMAGES_DIR, img_file)
                    if os.path.exists(path):
                        os.remove(path)
                flash("success", f" **{name}** and all its data were deleted.")
            else:
                flash("error", "Could not delete the product.")