import time
from typing import Callable, Dict, List, Optional
#import inspect
import configparser
import json
import requests
#import tempfile
#import os
from urllib.parse import urljoin
import csv
from datetime import datetime
import looker_sdk
from looker_sdk import error
from looker_sdk.sdk.api40 import models

##from looker_sdk.sdk.api40.methods import Looker40SDK



# ============================================================
# CONFIG - Loaded from INI file
# ============================================================

INI_FILE = "lookercbs.ini"

_cfg = configparser.ConfigParser()
_cfg.read(INI_FILE)


def _load_cfg(section: str, key: str, default: str = None) -> str:
    try:
        return _cfg.get(section, key)
    except (configparser.NoSectionError, configparser.NoOptionError):
        return default


_ms = "Migration"  # shorthand

SOURCE_FOLDER_ID    = _load_cfg(_ms, "source_folder_id",    "127")
TARGET_FOLDER_ID    = _load_cfg(_ms, "target_folder_id",    "155")
SOURCE_MODEL        = _load_cfg(_ms, "source_model",         "aging-dev-project")
TARGET_MODEL        = _load_cfg(_ms, "target_model",         "aging-prod-project")
PAGE_SIZE           = int(_load_cfg(_ms, "page_size",        "25"))
MAX_RETRIES         = int(_load_cfg(_ms, "max_retries",      "5"))
LAYOUT_HEIGHT_SCALE = float(_load_cfg(_ms, "layout_height_scale", "1"))
TEST_MODE           = _cfg.getboolean(_ms, "test_mode",  fallback=False)
TEST_LIMIT          = int(_load_cfg(_ms, "test_limit",       "10"))
CROSS_INSTANCE      = _cfg.getboolean(_ms, "cross_instance", fallback=False)


# ---- SDK Initialization ----

# def _build_sdk_from_section(section: str):
# #-> Looker40SDK:
#     """
#     Initialise a Looker 4.0 SDK from a named INI section.
#     Writes a temporary single-[Looker]-section ini so the standard
#     init40 loader works without any modifications to the SDK library.
#     """
#     sec = _cfg[section]
#     tmp_cfg = configparser.ConfigParser()
#     tmp_cfg["Looker"] = {k: v for k, v in sec.items()}
#     with tempfile.NamedTemporaryFile(mode="w", suffix=".ini", delete=False, encoding="utf-8") as f:
#         tmp_cfg.write(f)
#         tmp_path = f.name
#     try:
#         return looker_sdk.init40(tmp_path)
#     finally:
#         os.unlink(tmp_path)
def _build_sdk_from_section(section: str):
    return looker_sdk.init40(config_file=INI_FILE, section=section)


if CROSS_INSTANCE:
    source_sdk = _build_sdk_from_section("Looker_Source")
    target_sdk = _build_sdk_from_section("Looker_Target")
    print(
        f"🔀 Cross-instance mode:\n"
        f"   Source → {_cfg['Looker_Source'].get('base_url', '?')}\n"
        f"   Target → {_cfg['Looker_Target'].get('base_url', '?')}"
    )
else:
    source_sdk = target_sdk = looker_sdk.init40(INI_FILE)
    print("📍 Same-instance mode")

# All existing write-operation helpers reference the global `sdk`.
# Pointing it at target_sdk keeps them correct without any signature changes.
sdk = target_sdk


# ============================================================
# RETRY WRAPPER (DO NOT SWALLOW ERRORS)
# ============================================================

def retryable(fn, *args, **kwargs):
    last_error = None

    for attempt in range(1, MAX_RETRIES + 1):
        try:
            return fn(*args, **kwargs)
        except error.SDKError as e:
            last_error = e
            wait = 2 ** attempt
            print(
                f"\n❌ SDKError attempt {attempt}/{MAX_RETRIES}"
                f"\n→ message: {getattr(e, 'message', None)}"
                f"\n→ errors:  {getattr(e, 'errors', None)}"
                f"\n→ retrying in {wait}s\n"
            )
            time.sleep(wait)
        except Exception as e:
            last_error = e
            print(f"\n❌ Non-SDK exception: {e}\n")
            break

    print("\n🚨 FINAL FAILURE:")
    raise last_error


def fetch_dashboards(folder_id: str) -> List[models.Dashboard]:
    # Reads from SOURCE instance
    dashboards = []
    offset = 0

    while True:
        batch = retryable(
            source_sdk.search_dashboards,
            folder_id=folder_id,
            limit=PAGE_SIZE,
            offset=offset,
        )
        if not batch:
            break
        dashboards.extend(batch)
        if len(batch) < PAGE_SIZE:
            break
        offset += PAGE_SIZE

    return dashboards

def dashboard_exists(title: str, folder_id: str):
    """
    Returns the existing dashboard object if found, otherwise None.
    """
    existing = retryable(
        sdk.search_dashboards,
        title=title,
        folder_id=folder_id,
        limit=1,
    )
    return existing[0] if existing else None


def _dashboard_exists(title: str, folder_id: str) -> bool:
    existing = retryable(
        sdk.search_dashboards,
        title=title,
        folder_id=folder_id,
        limit=1,
    )
    return bool(existing)


def get_element_vis_config(el) -> Optional[dict]:
    if hasattr(el, "vis_config") and el.vis_config:
        return el.vis_config

    rm = getattr(el, "result_maker", None)
    if isinstance(rm, dict):
        return rm.get("vis_config")
    if rm and hasattr(rm, "vis_config"):
        return rm.vis_config

    return None


def get_available_fields(model: str, explore: str) -> set:
    exp = retryable(sdk.lookml_model_explore, model, explore)
    names = set()

    for group in ["dimensions", "measures", "filters", "parameters"]:
        for f in getattr(exp.fields, group, []) or []:
            names.add(f.name)

    return names


def field_exists(field: str, available: set) -> bool:
    if field in available:
        return True
    suffix = field.split(".")[-1]
    return any(f.endswith(f".{suffix}") or f == suffix for f in available)


def get_dashboard_layouts(dashboard_id: str, sdk_instance=None):
    """
    Return dashboard layouts using the correct SDK method for this SDK version.
    sdk_instance: pass source_sdk or target_sdk explicitly; defaults to global sdk (target).
    """
    _sdk = sdk_instance or sdk
    for name in ("dashboard_dashboard_layouts", "dashboard_layouts", "dashboard_layout"):
        fn = getattr(_sdk, name, None)
        if fn:
            return retryable(fn, dashboard_id)
    return []


def get_sdk_method(*names: str) -> Optional[Callable]:
    """Return the first sdk method that exists for the given candidate names."""
    for name in names:
        fn = getattr(sdk, name, None)
        if callable(fn):
            return fn
    return None


def safe_update_dashboard_element(el_id: str, body: dict):
    updater = get_sdk_method("update_dashboard_element", "update_dashboarddashboard_element")
    if not updater:
        raise RuntimeError("No SDK method available to update dashboard element")
    return retryable(updater, el_id, body=body)


def safe_create_query_with_customs(base_query: models.WriteQuery, dyn, tc=None):
    """
    Create a query with dynamic_fields and table_calculations via update_query.
    """
    new_query = retryable(
        sdk.create_query,
        body=models.WriteQuery(
            model=base_query.model,
            view=base_query.view,
            fields=base_query.fields,
            pivots=base_query.pivots,
            fill_fields=base_query.fill_fields,
            filters=base_query.filters,
            filter_expression=base_query.filter_expression,
            sorts=base_query.sorts,
            limit=base_query.limit,
            column_limit=base_query.column_limit,
            total=base_query.total,
            row_total=base_query.row_total,
            subtotals=base_query.subtotals,
            vis_config=base_query.vis_config,
            filter_config=base_query.filter_config,
            visible_ui_sections=base_query.visible_ui_sections,
            dynamic_fields=dyn if dyn else None,
        ),
    )

    if tc:
        try:
            retryable(
                sdk.update_query,
                query_id=new_query.id,
                body=models.WriteQuery(table_calculations=tc)
            )
        except Exception as e:
            print(f"    ⚠ Failed to apply table_calculations to query {new_query.id}: {e}")

    return new_query


def raw_create_layout_component_api(body: dict):
    """
    Uses the active TARGET SDK session to send a raw POST request.
    Bypasses the 'Google Sign In' page by reusing the SDK's valid token.
    """
    try:
        transport = sdk.transport  # sdk = target_sdk
        base_url = transport.settings.base_url.rstrip("/")
        headers = transport.settings.headers
    except Exception as e:
        print(f"    ⚠ Could not access SDK internals: {e}")
        return 500, "SDK Internal Access Failed", None

    url = f"{base_url}/dashboard_layout_components"

    try:
        r = requests.post(url, headers=headers, json=body, timeout=15)
        try:
            return r.status_code, r.text, r.json()
        except ValueError:
            return r.status_code, r.text, None
    except Exception as e:
        return 0, str(e), None


def _raw_create_layout_component_api(body: dict):
    """
    POST /api/4.0/dashboard_layout_components (raw HTTP fallback).
    """
    base, token = get_looker_auth_token_from_ini()
    url = f"{base}/api/4.0/dashboard_layout_components"
    headers = {"Authorization": f"token {token}", "Content-Type": "application/json"}
    r = requests.post(url, headers=headers, data=json.dumps(body, ensure_ascii=False).encode("utf-8"), timeout=15)
    try:
        return r.status_code, r.text, r.json()
    except Exception:
        return r.status_code, r.text, None


def raw_update_layout_component_api(layout_component_id: str, body: dict):
    """
    Uses the active TARGET SDK session to send a raw PATCH request.
    """
    try:
        transport = sdk.transport  # sdk = target_sdk
        base_url = transport.settings.base_url.rstrip("/")
        headers = transport.settings.headers
    except Exception as e:
        return 500, f"SDK Internal Access Failed: {e}", None

    url = f"{base_url}/dashboard_layout_components/{layout_component_id}"

    try:
        r = requests.patch(url, headers=headers, json=body, timeout=15)
        try:
            return r.status_code, r.text, r.json()
        except ValueError:
            return r.status_code, r.text, None
    except Exception as e:
        return 0, str(e), None


def _raw_update_layout_component_api(layout_component_id: str, body: dict):
    """
    PATCH /api/4.0/dashboard_layout_components/{id}
    """
    base, token = get_looker_auth_token_from_ini()
    url = f"{base}/api/4.0/dashboard_layout_components/{layout_component_id}"
    headers = {"Authorization": f"token {token}", "Content-Type": "application/json"}
    r = requests.patch(url, headers=headers, data=json.dumps(body, ensure_ascii=False).encode("utf-8"), timeout=15)
    text = r.text or ""
    if "html" in (r.headers.get("content-type", "") or "").lower() or "<html" in text.lower():
        raise RuntimeError("Raw PATCH returned HTML (likely SSO redirect). Check lookercbs.ini base_url and API credentials")
    try:
        return r.status_code, r.text, r.json()
    except Exception:
        return r.status_code, r.text, None


def update_layout_component_with_fallback(layout_id: str, layout_comp_obj, desired: dict):
    """
    Safely update a layout component.
    """
    comp_id = getattr(layout_comp_obj, "id", None) or layout_comp_obj.get("id")
    if not comp_id:
        return False

    body_model = models.WriteDashboardLayoutComponent(**desired)

    if hasattr(sdk, "update_dashboard_layout_component"):
        try:
            retryable(
                sdk.update_dashboard_layout_component,
                dashboard_layout_component_id=comp_id,
                body=body_model
            )
            return True
        except Exception as e:
            print(f"    ⚠ SDK update failed: {e}")

    print("    -> Attempting Raw API update...")
    st, txt, jb = raw_update_layout_component_api(comp_id, desired)

    if st in (200, 201):
        return True

    print(f"    ❌ Raw update failed: Status {st}, {txt[:100]}")
    return False


def safe_create_layout_component(write_body: models.WriteDashboardLayoutComponent):
    """
    Robust creation wrapper.
    """
    if hasattr(sdk, "create_dashboard_layout_component"):
        try:
            return retryable(sdk.create_dashboard_layout_component, body=write_body)
        except Exception:
            pass

    print("    -> Attempting Raw API creation (using SDK session)...")

    body_dict = {
        "dashboard_layout_id": write_body.dashboard_layout_id,
        "dashboard_element_id": write_body.dashboard_element_id,
        "row": write_body.row,
        "column": write_body.column,
        "width": write_body.width,
        "height": write_body.height,
    }

    st, txt, jb = raw_create_layout_component_api(body_dict)

    if st in (200, 201) and jb and jb.get("id"):
        return jb

    if "html" in (txt or "").lower():
        raise RuntimeError("Still hitting HTML login page. Check your lookercbs.ini Base URL format.")

    raise RuntimeError(f"Failed to create layout component. Status: {st}, Response: {txt[:200]}")


def attach_dynamic_fields_to_query(query_id: str, dyn_defs: list):
    applied, failed = [], []
    if not dyn_defs:
        return applied, failed

    try:
        retryable(sdk.update_query, query_id, body=models.WriteQuery(dynamic_fields=dyn_defs))
        applied = dyn_defs
    except Exception:
        for d in dyn_defs:
            try:
                retryable(sdk.update_query, query_id, body=models.WriteQuery(dynamic_fields=[d]))
                applied.append(d)
            except Exception as e:
                failed.append((d, repr(e)))
    return applied, failed


def _log_field_def(item):
    if isinstance(item, dict):
        return {k: item.get(k) for k in ("name", "sql", "expression", "value") if k in item}
    return str(item)[:200]


# ---------------- Clone a query safely ----------------
def clone_query_exact(src_query: models.Query) -> models.Query:
    dyn = getattr(src_query, "dynamic_fields", None) or []
    table_calcs = getattr(src_query, "table_calculations", None) or []

    new_query = retryable(
        sdk.create_query,  # sdk = target_sdk → creates on target
        body=models.WriteQuery(
            model=TARGET_MODEL,
            view=src_query.view,
            fields=src_query.fields,
            pivots=src_query.pivots,
            fill_fields=src_query.fill_fields,
            filters=src_query.filters,
            filter_expression=src_query.filter_expression,
            sorts=src_query.sorts,
            limit=src_query.limit,
            column_limit=src_query.column_limit,
            total=src_query.total,
            row_total=src_query.row_total,
            subtotals=src_query.subtotals,
            vis_config=src_query.vis_config,
            filter_config=src_query.filter_config,
            visible_ui_sections=src_query.visible_ui_sections,
            dynamic_fields=dyn if dyn else None,
        ),
    )

    if table_calcs:
        try:
            retryable(
                sdk.update_query,
                query_id=new_query.id,
                body=models.WriteQuery(table_calculations=table_calcs)
            )
        except Exception as e:
            print(f"    ⚠ Failed to apply table_calculations to query {new_query.id}: {e}")

    return new_query


def get_looker_auth_token_from_ini(ini_path: str = INI_FILE, section: str = None):
    """
    Return (base_url, access_token) for raw API fallback calls.
    section: INI section to read credentials from.
             Defaults to 'Looker_Target' in cross-instance mode, else 'Looker'.
    """
    if section is None:
        section = "Looker_Target" if CROSS_INSTANCE else "Looker"

    cfg = configparser.ConfigParser()
    cfg.read(ini_path)
    if section not in cfg:
        raise RuntimeError(f"{ini_path} missing [{section}] section")
    sec = cfg[section]
    base_url = sec.get("base_url") or sec.get("host") or sec.get("base_uri")
    client_id = sec.get("client_id")
    client_secret = sec.get("client_secret")
    if not (base_url and client_id and client_secret):
        raise RuntimeError(f"{ini_path} missing base_url/client_id/client_secret in [{section}]")
    login_url = urljoin(base_url.rstrip("/") + "/", f"api/4.0/login?client_id={client_id}&client_secret={client_secret}")
    r = requests.post(login_url, timeout=15)
    r.raise_for_status()
    token = r.json().get("access_token")
    if not token:
        raise RuntimeError(f"no access_token returned from {login_url}: {r.status_code} {r.text!r}")
    return base_url.rstrip("/"), token


def set_dashboard_active_layout(dashboard_id: str, dashboard_layout_id: str):
    """
    Try to set the dashboard's active layout to the provided id.
    """
    updater = get_sdk_method("update_dashboard", "update_dashboarddashboard")
    if not updater:
        print(f"    -> Cannot set dashboard active layout: no update_dashboard SDK method")
        return
    try:
        try:
            retryable(updater, dashboard_id, body=models.WriteDashboard(dashboard_layout_id=dashboard_layout_id))
        except Exception:
            retryable(updater, dashboard_id, body={"dashboard_layout_id": dashboard_layout_id})
        print(f"    -> Set dashboard {dashboard_id} active layout to {dashboard_layout_id}")
    except Exception as e:
        print(f"    -> Failed to set dashboard active layout: {e}")


# ============================================================
# COMPREHENSIVE ATTRIBUTE COPYING FUNCTIONS
# ============================================================

def copy_dashboard_element_attributes(source_element, target_element_id, dashboard_id):
    """
    Copy all possible attributes from source element to target element.
    """
    writable_attrs = [
        'title', 'title_hidden', 'title_text', 'title_text_as_html',
        'subtitle_text', 'subtitle_text_as_html',
        'body_text', 'body_text_as_html',
        'note_display', 'note_state', 'note_text', 'note_text_as_html',
        'refresh_interval', 'refresh_interval_to_i',
        'rich_content_json',
        'aria_description',
        'extension_id'
    ]

    updates = {}

    for attr in writable_attrs:
        value = getattr(source_element, attr, None)
        if value is not None:
            updates[attr] = value

    if updates:
        try:
            safe_update_dashboard_element(target_element_id, updates)
            print(f"    ✓ Copied {len(updates)} attributes: {list(updates.keys())}")
            return True
        except Exception as e:
            print(f"    ⚠ Bulk attribute update failed: {e}, trying individually...")
            success_count = 0
            for key, value in updates.items():
                try:
                    safe_update_dashboard_element(target_element_id, {key: value})
                    success_count += 1
                except Exception as e_single:
                    print(f"    ⚠ Failed to set {key}: {e_single}")

            if success_count > 0:
                print(f"    ✓ Successfully set {success_count}/{len(updates)} attributes")
            return success_count > 0

    return False


def copy_dashboard_attributes(source_dashboard, target_dashboard_id):
    """
    Copy all dashboard-level attributes beyond just title/description.
    """
    writable_attrs = [
        'description', 'hidden', 'query_timezone',
        'refresh_interval', 'refresh_interval_to_i',
        'background_color', 'text_tile_text_color',
        'tile_background_color', 'tile_text_color',
        'show_title', 'title_color',
        'show_filters_bar', 'load_configuration',
        'lookml_link_id', 'crossfilter_enabled',
        'appearance'
    ]

    updates = {}
    for attr in writable_attrs:
        value = getattr(source_dashboard, attr, None)
        if value is not None:
            updates[attr] = value

    if updates:
        try:
            updater = get_sdk_method("update_dashboard", "update_dashboarddashboard")
            if updater:
                try:
                    retryable(updater, target_dashboard_id, body=models.WriteDashboard(**updates))
                except Exception:
                    retryable(updater, target_dashboard_id, body=updates)
                print(f"  ✓ Copied {len(updates)} dashboard attributes: {list(updates.keys())}")
                return True
        except Exception as e:
            print(f"  ⚠ Failed to copy dashboard attributes: {e}")

    return False


def create_dashboard_filter_complete(source_filter, target_dashboard_id):
    """
    Create dashboard filter with ALL available attributes.
    """
    writable_attrs = {
        'dashboard_id': target_dashboard_id,
        'name': source_filter.name,
        'title': source_filter.title,
        'type': source_filter.type,
        'default_value': source_filter.default_value,
        'model': TARGET_MODEL,
        'explore': source_filter.explore,
        'dimension': source_filter.dimension,
    }

    optional_attrs = [
        'allow_multiple_values',
        'required',
        'ui_config',
        'row',
        'listens_to_filters',
        'field',
    ]

    for attr in optional_attrs:
        value = getattr(source_filter, attr, None)
        if value is not None:
            writable_attrs[attr] = value

    writable_attrs = {k: v for k, v in writable_attrs.items() if v is not None}

    return retryable(
        sdk.create_dashboard_filter,
        body=models.CreateDashboardFilter(**writable_attrs)
    )


# ============================================================
# MAIN MIGRATION
# ============================================================

def migrate_dashboards():
    dashboards = fetch_dashboards(SOURCE_FOLDER_ID)
    print(f"Found {len(dashboards)} dashboards")

    csv_filename = f"dashboard_migration_map_{datetime.now().strftime('%Y%m%d_%H%M%S')}.csv"
    csv_file = open(csv_filename, 'w', newline='', encoding='utf-8')
    csv_writer = csv.writer(csv_file)
    csv_writer.writerow([
        'Source_Dashboard_ID',
        'Source_Slug',
        'Source_Dashboard_Title',
        'Target_Dashboard_ID',
        'Target_Slug',
        'Target_Dashboard_Title',
        'Migration_Status',
        'Timestamp'
    ])

    if TEST_MODE:
        print(f"🧪 TEST MODE ENABLED: Will migrate up to {TEST_LIMIT} dashboard(s)")
    print(f"📝 CSV mapping file created: {csv_filename}\n")

    q = 0
    for dash in dashboards:
        q += 1
        if TEST_MODE and q > TEST_LIMIT:
            break
        print(f"\n🚀 Migrating dashboard: {dash.title}")

        existing_target = dashboard_exists(dash.title, TARGET_FOLDER_ID)

        if existing_target:
            print(f"⚠ Dashboard already exists, skipping: {dash.title}")
            csv_writer.writerow([
                dash.id,
                getattr(dash, 'slug', ''),
                dash.title,
                existing_target.id,
                getattr(existing_target, 'slug', ''),
                dash.title,
                'SKIPPED_EXISTS',
                datetime.now().strftime('%Y-%m-%d %H:%M:%S')
            ])
            csv_file.flush()
            continue

        # ----------------------------------------------------
        # 1. Create dashboard shell
        # ----------------------------------------------------
        new_dash = retryable(
            sdk.create_dashboard,
            body=models.WriteDashboard(
                title=dash.title,
                description=dash.description,
                folder_id=TARGET_FOLDER_ID,
            ),
        )

        copy_dashboard_attributes(dash, new_dash.id)

        csv_writer.writerow([
            dash.id,
            getattr(dash, 'slug', ''),
            dash.title,
            new_dash.id,
            getattr(new_dash, 'slug', ''),
            new_dash.title,
            'SUCCESS',
            datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        ])
        csv_file.flush()

        element_id_map: Dict[str, str] = {}

        # ----------------------------------------------------
        # 2. Dashboard elements
        # ----------------------------------------------------
        elements = retryable(source_sdk.dashboard_dashboard_elements, dash.id)  # SOURCE read
        print(f"  Found {len(elements)} elements to migrate")

        for el in elements:
            print(f"  → Tile: {el.title or 'Untitled'} (type: {el.type})")

            filterables_config = None
            if hasattr(el, 'result_maker') and el.result_maker:
                rm = el.result_maker
                if isinstance(rm, dict):
                    filterables_config = rm.get('filterables')
                elif hasattr(rm, 'filterables'):
                    filterables_config = rm.filterables

            src_query = None
            new_query = None

            if el.query_id:
                try:
                    src_query = retryable(source_sdk.query, el.query_id)  # SOURCE read
                    new_query = clone_query_exact(src_query)
                except Exception as e:
                    print(f"    ⚠ Failed to clone query: {e}")
                    new_query = None

            try:
                created_el = retryable(
                    sdk.create_dashboard_element,
                    models.WriteDashboardElement(
                        dashboard_id=new_dash.id,
                        query_id=new_query.id if new_query else None,
                        look_id=getattr(el, 'look_id', None),
                        type=el.type,
                        title=el.title,
                    ),
                )
                element_id_map[el.id] = created_el.id

            except Exception as e:
                print(f"    ❌ FAILED to create element: {e}")
                continue

            try:
                copy_dashboard_element_attributes(el, created_el.id, new_dash.id)
                vis_config = get_element_vis_config(el)
                if vis_config:
                    safe_update_dashboard_element(created_el.id, {"vis_config": vis_config})
            except Exception:
                pass

            if filterables_config:
                try:
                    if isinstance(filterables_config, list):
                        for item in filterables_config:
                            if isinstance(item, dict) and item.get('model') == SOURCE_MODEL:
                                item['model'] = TARGET_MODEL

                    safe_update_dashboard_element(
                        created_el.id,
                        {"result_maker": {"filterables": filterables_config}}
                    )
                except Exception:
                    pass

        print(f"\n  ✅ Migrated {len(element_id_map)}/{len(elements)} elements successfully")

        # ----------------------------------------------------
        # 3. Layouts & 4. Components
        # ----------------------------------------------------
        source_layouts = get_dashboard_layouts(dash.id,      source_sdk)  # SOURCE read
        target_layouts = get_dashboard_layouts(new_dash.id,  target_sdk)  # TARGET read

        layout_map = {}

        for src_layout in source_layouts:
            matching_target = next((tl for tl in target_layouts if tl.type == src_layout.type), None)
            if matching_target:
                layout_map[src_layout.id] = matching_target.id
                if src_layout.active and not matching_target.active:
                    try:
                        retryable(sdk.update_dashboard_layout, matching_target.id, body=models.WriteDashboardLayout(active=True))
                    except:
                        pass
            else:
                try:
                    new_layout = retryable(
                        sdk.create_dashboard_layout,
                        body=models.WriteDashboardLayout(
                            dashboard_id=new_dash.id,
                            type=src_layout.type,
                            active=src_layout.active
                        )
                    )
                    layout_map[src_layout.id] = new_layout.id
                except Exception as e:
                    print(f"    ⚠ Skipped layout creation {src_layout.type}: {e}")

        for src_layout_id, target_layout_id in layout_map.items():
            src_components = retryable(source_sdk.dashboard_layout_dashboard_layout_components, src_layout_id)  # SOURCE read
            if not src_components:
                continue

            target_components = retryable(sdk.dashboard_layout_dashboard_layout_components, target_layout_id)
            target_comp_lookup = {c.dashboard_element_id: c for c in target_components}

            print(f"    → Positioning {len(src_components)} components on layout {target_layout_id}")

            for src_comp in src_components:
                if src_comp.dashboard_element_id not in element_id_map:
                    continue

                target_element_id = element_id_map[src_comp.dashboard_element_id]
                existing_comp = target_comp_lookup.get(target_element_id)

                desired_body = {
                    "row":    int(getattr(src_comp, "row",    0) or 0),
                    "column": int(getattr(src_comp, "column", 0) or 0),
                    "width":  max(1, min(24, int(getattr(src_comp, "width",  1) or 1))),
                    "height": max(1, int((getattr(src_comp, "height", 1) or 1) * LAYOUT_HEIGHT_SCALE))
                }

                if existing_comp:
                    update_layout_component_with_fallback(target_layout_id, existing_comp, desired_body)
                else:
                    try:
                        safe_create_layout_component(models.WriteDashboardLayoutComponent(
                            dashboard_layout_id=target_layout_id,
                            dashboard_element_id=target_element_id,
                            **desired_body
                        ))
                    except Exception as e:
                        print(f"      ⚠ Failed to position element {target_element_id}: {e}")

            if any(l.active for l in source_layouts if l.id == src_layout_id):
                set_dashboard_active_layout(new_dash.id, target_layout_id)

        # ----------------------------------------------------
        # 5. Dashboard filters
        # ----------------------------------------------------
        filters = retryable(source_sdk.dashboard_dashboard_filters, dash.id)  # SOURCE read
        for f in filters:
            try:
                create_dashboard_filter_complete(f, new_dash.id)
            except Exception as e:
                print(f"  ⚠ Failed to create filter {f.name}: {e}")

        print(f"✅ Finished: {dash.title}")

    csv_file.close()
    print(f"\n📝 Dashboard migration mapping saved to: {csv_filename}")


def __migrate_dashboards():
    dashboards = fetch_dashboards(SOURCE_FOLDER_ID)
    print(f"Found {len(dashboards)} dashboards")

    csv_filename = f"dashboard_migration_map_{datetime.now().strftime('%Y%m%d_%H%M%S')}.csv"
    csv_file = open(csv_filename, 'w', newline='', encoding='utf-8')
    csv_writer = csv.writer(csv_file)
    csv_writer.writerow(['Source_Dashboard_ID', 'Source_Dashboard_Title', 'Target_Dashboard_ID', 'Target_Dashboard_Title', 'Migration_Status', 'Timestamp'])

    if TEST_MODE:
        print(f"🧪 TEST MODE ENABLED: Will migrate up to {TEST_LIMIT} dashboard(s)")
    print(f"📝 CSV mapping file created: {csv_filename}\n")

    q = 0
    for dash in dashboards:
        q += 1
        if TEST_MODE and q > TEST_LIMIT:
            break
        print(f"\n🚀 Migrating dashboard: {dash.title}")

        if dashboard_exists(dash.title, TARGET_FOLDER_ID):
            print(f"⚠ Dashboard already exists, skipping: {dash.title}")
            csv_writer.writerow([dash.id, dash.title, 'N/A', dash.title, 'SKIPPED_EXISTS', datetime.now().strftime('%Y-%m-%d %H:%M:%S')])
            csv_file.flush()
            continue

        new_dash = retryable(
            sdk.create_dashboard,
            body=models.WriteDashboard(
                title=dash.title,
                description=dash.description,
                folder_id=TARGET_FOLDER_ID,
            ),
        )

        copy_dashboard_attributes(dash, new_dash.id)

        csv_writer.writerow([dash.id, dash.title, new_dash.id, new_dash.title, 'SUCCESS', datetime.now().strftime('%Y-%m-%d %H:%M:%S')])
        csv_file.flush()

        element_id_map: Dict[str, str] = {}
        query_id_map:   Dict[str, str] = {}

        elements = retryable(source_sdk.dashboard_dashboard_elements, dash.id)  # SOURCE read
        print(f"  Found {len(elements)} elements to migrate")

        for el in elements:
            print(f"  → Tile: {el.title or 'Untitled'} (type: {el.type})")

            filterables_config = None
            if hasattr(el, 'result_maker') and el.result_maker:
                rm = el.result_maker
                if isinstance(rm, dict):
                    filterables_config = rm.get('filterables')
                elif hasattr(rm, 'filterables'):
                    filterables_config = rm.filterables
                    if filterables_config and not isinstance(filterables_config, (list, dict)):
                        try:
                            filterables_config = [
                                {
                                    'model': getattr(f, 'model', None),
                                    'view':  getattr(f, 'view',  None),
                                    'name':  getattr(f, 'name',  None),
                                    'listen': [
                                        {
                                            'dashboard_filter_name': getattr(li, 'dashboard_filter_name', None),
                                            'field': getattr(li, 'field', None)
                                        }
                                        for li in (getattr(f, 'listen', None) or [])
                                    ] if hasattr(f, 'listen') and getattr(f, 'listen', None) else []
                                }
                                for f in filterables_config
                            ]
                        except Exception as e:
                            print(f"    ⚠ Failed to extract filterables config: {e}")
                            filterables_config = None

            src_query = None
            new_query = None

            if el.query_id:
                print(f"    → Query-based tile (query_id: {el.query_id})")
                try:
                    src_query = retryable(source_sdk.query, el.query_id)  # SOURCE read

                    available     = get_available_fields(TARGET_MODEL, src_query.view)
                    valid_fields   = [f for f in (src_query.fields or []) if     field_exists(f, available)]
                    invalid_fields = [f for f in (src_query.fields or []) if not field_exists(f, available)]

                    if invalid_fields:
                        print(f"    ⚠ Warning: {len(invalid_fields)} fields not found in target: {invalid_fields[:3]}")
                    if valid_fields:
                        print(f"    ✓ {len(valid_fields)} valid fields found")

                    new_query = clone_query_exact(src_query)
                    print(f"    ✓ Created query {new_query.id}")

                except Exception as e:
                    print(f"    ⚠ Failed to clone query: {e}")
                    print(f"    → Will create tile without query")
                    new_query = None
            elif el.look_id:
                print(f"    → Look-based tile (look_id: {el.look_id})")
            else:
                print(f"    → Non-query tile (text, button, etc.)")

            try:
                created_el = retryable(
                    sdk.create_dashboard_element,
                    models.WriteDashboardElement(
                        dashboard_id=new_dash.id,
                        query_id=new_query.id if new_query else None,
                        look_id=getattr(el, 'look_id', None),
                        type=el.type,
                        title=el.title,
                    ),
                )
                element_id_map[el.id] = created_el.id
                print(f"    ✓ Created element {created_el.id}")

            except Exception as e:
                print(f"    ❌ FAILED to create element: {e}")
                print(f"    → Skipping this tile")
                continue

            try:
                copy_dashboard_element_attributes(el, created_el.id, new_dash.id)
            except Exception as e:
                print(f"    ⚠ Failed to copy attributes: {e}")

            vis_config = get_element_vis_config(el)
            if vis_config:
                try:
                    safe_update_dashboard_element(created_el.id, {"vis_config": vis_config})
                    print(f"    ✓ Applied vis_config")
                except Exception as e:
                    print(f"    ⚠ Failed to apply vis_config: {e}")

            if filterables_config:
                try:
                    updated_filterables = []
                    for filterable in filterables_config:
                        if isinstance(filterable, dict):
                            updated_filterable = filterable.copy()
                            if updated_filterable.get('model') == SOURCE_MODEL:
                                updated_filterable['model'] = TARGET_MODEL
                            updated_filterables.append(updated_filterable)
                        else:
                            updated_filterables.append(filterable)

                    safe_update_dashboard_element(
                        created_el.id,
                        {"result_maker": {"filterables": updated_filterables}}
                    )
                    print(f"    ✓ Applied filter listening for {len(updated_filterables)} filterable(s)")
                except Exception as e:
                    print(f"    ⚠ Failed to apply filterables config: {e}")
                    try:
                        safe_update_dashboard_element(
                            created_el.id,
                            {"result_maker": {"filterables": filterables_config}}
                        )
                        print(f"    ✓ Applied filter listening (fallback method)")
                    except Exception as e2:
                        print(f"    ⚠ Failed filterables fallback: {e2}")

        print(f"\n  ✅ Migrated {len(element_id_map)}/{len(elements)} elements successfully")

        source_layouts = get_dashboard_layouts(dash.id,      source_sdk)  # SOURCE read
        target_layouts = get_dashboard_layouts(new_dash.id,  target_sdk)  # TARGET read

        layout_map = {}

        for src_layout in source_layouts:
            matching_target = next((tl for tl in target_layouts if tl.type == src_layout.type), None)
            if matching_target:
                layout_map[src_layout.id] = matching_target.id
                if src_layout.active and not matching_target.active:
                    try:
                        retryable(sdk.update_dashboard_layout, matching_target.id, body=models.WriteDashboardLayout(active=True))
                    except:
                        pass
            else:
                try:
                    new_layout = retryable(
                        sdk.create_dashboard_layout,
                        body=models.WriteDashboardLayout(
                            dashboard_id=new_dash.id,
                            type=src_layout.type,
                            active=src_layout.active
                        )
                    )
                    layout_map[src_layout.id] = new_layout.id
                except Exception as e:
                    print(f"    ⚠ Skipped layout creation {src_layout.type}: {e}")

        for src_layout_id, target_layout_id in layout_map.items():
            src_components = retryable(source_sdk.dashboard_layout_dashboard_layout_components, src_layout_id)  # SOURCE read
            if not src_components:
                continue

            target_components  = retryable(sdk.dashboard_layout_dashboard_layout_components, target_layout_id)
            target_comp_lookup = {c.dashboard_element_id: c for c in target_components}

            print(f"    → Positioning {len(src_components)} components on layout {target_layout_id}")

            for src_comp in src_components:
                if src_comp.dashboard_element_id not in element_id_map:
                    continue

                target_element_id = element_id_map[src_comp.dashboard_element_id]
                existing_comp     = target_comp_lookup.get(target_element_id)

                desired_body = {
                    "row":    int(getattr(src_comp, "row",    0) or 0),
                    "column": int(getattr(src_comp, "column", 0) or 0),
                    "width":  max(1, min(24, int(getattr(src_comp, "width",  1) or 1))),
                    "height": max(1, int((getattr(src_comp, "height", 1) or 1) * LAYOUT_HEIGHT_SCALE))
                }

                if existing_comp:
                    update_layout_component_with_fallback(target_layout_id, existing_comp, desired_body)
                else:
                    try:
                        safe_create_layout_component(models.WriteDashboardLayoutComponent(
                            dashboard_layout_id=target_layout_id,
                            dashboard_element_id=target_element_id,
                            **desired_body
                        ))
                    except Exception as e:
                        print(f"      ⚠ Failed to position element {target_element_id}: {e}")

            set_dashboard_active_layout(new_dash.id, target_layout_id)

        filters = retryable(source_sdk.dashboard_dashboard_filters, dash.id)  # SOURCE read

        for f in filters:
            try:
                create_dashboard_filter_complete(f, new_dash.id)
                print(f"  ✓ Created filter: {f.title or f.name}")
            except Exception as e:
                print(f"  ⚠ Failed to create filter {f.name}: {e}")

        print(f"✅ Finished: {dash.title}")

    csv_file.close()
    print(f"\n📝 Dashboard migration mapping saved to: {csv_filename}")


# ============================================================
# ENTRY POINT
# ============================================================

if __name__ == "__main__":
    migrate_dashboards()












# [Looker]
# client_id=zyKhTrjjBxrdRmmD3DTv
# client_secret=4cmtMr7jQv8Z3JNYvRw3fz5H
# base_url=https://dashboard.cbs.gov.il


# ================================================================
# lookercbs.ini - Looker Dashboard Migration Configuration
# ================================================================
#
# MODES:
#   Same-instance : set cross_instance = false  (uses [Looker] section)
#   Cross-instance: set cross_instance = true   (uses [Looker_Source] + [Looker_Target])
# ================================================================


# ----------------------------------------------------------------
# [Migration] - All migration settings (replaces hardcoded vars)
# ----------------------------------------------------------------
[Migration]

# Folder IDs to read from / write to
source_folder_id    = 127
target_folder_id    = 107
#  155

# LookML model names
source_model        = aging-dev-project
target_model        = aging
# aging-prod-project

# Pagination
page_size           = 25

# Retry behaviour
max_retries         = 1

# Layout scaling (increase to 2 or 3 if tiles appear too short)
layout_height_scale = 1

# Test mode: set to true to migrate only test_limit dashboards
test_mode           = false
test_limit          = 3

# Set to true to use separate source / target Looker instances below
cross_instance      = true


# ----------------------------------------------------------------
# [Looker] - Used when cross_instance = false (single instance)
# ----------------------------------------------------------------
[Looker]
base_url      = https://dashboard.cbs.gov.il
client_id     = zyKhTrjjBxrdRmmD3DTv
client_secret = 4cmtMr7jQv8Z3JNYvRw3fz5H
verify_ssl    = true
timeout       = 120


# ----------------------------------------------------------------
# [Looker_Source] - Source instance (cross_instance = true only)
# ----------------------------------------------------------------
[Looker_Source]
base_url      = https://dashboard.cbs.gov.il
client_id     = zyKhTrjjBxrdRmmD3DTv
client_secret = 4cmtMr7jQv8Z3JNYvRw3fz5H
verify_ssl    = true
timeout       = 120


# ----------------------------------------------------------------
# [Looker_Target] - Target instance (cross_instance = true only)
# ----------------------------------------------------------------
[Looker_Target]
base_url      = https://jutomate.cloud.looker.com
client_id     = zDJkWzQrnB82P947Bxbj
client_secret = 9Bks2fsnrJvNJDk9ZykkhSPM
verify_ssl    = true
timeout       = 120
