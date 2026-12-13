# Official vLLM nightly image + the Python files this branch changes on top of it.
# Build context is prepared by .github/workflows/build-pr-overlay-image.yml.
ARG BASE_IMAGE
FROM ${BASE_IMAGE}

COPY . /tmp/pr-overlay
RUN set -eu; \
    SITE=$(python3 -c "import importlib.util as u, os; \
print(os.path.dirname(u.find_spec('vllm').submodule_search_locations[0]))"); \
    cd "$SITE"; \
    if [ -s /tmp/pr-overlay/base.sha256 ]; then sha256sum --check --quiet /tmp/pr-overlay/base.sha256; fi; \
    cp -r /tmp/pr-overlay/overlay/vllm/. vllm/; \
    if [ -s /tmp/pr-overlay/deleted.txt ]; then xargs -r rm -f < /tmp/pr-overlay/deleted.txt; fi; \
    xargs -r python3 -m compileall -q < /tmp/pr-overlay/changed.txt; \
    python3 -c "import vllm.v1.core.kv_cache_manager, vllm.v1.core.kv_cache_planning"; \
    rm -rf /tmp/pr-overlay
