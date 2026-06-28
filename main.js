const API_URL =
    "http://localhost:3000";

/* ===========================
   DASHBOARD
=========================== */

async function loadDashboard() {

    try {

        const response =
            await fetch(
                `${API_URL}/assets`
            );

        const assets =
            await response.json();

        const totalAssets =
            document.getElementById(
                "totalAssets"
            );

        if (totalAssets) {

            totalAssets.textContent =
                assets.length;
        }

    } catch (error) {

        console.error(error);
    }
}

/* ===========================
   LOAD ASSETS
=========================== */

async function loadAssets() {

    const tableBody =
        document.querySelector(
            "#assetsTable tbody"
        );

    if (!tableBody) return;

    try {

        const response =
            await fetch(
                `${API_URL}/assets`
            );

        const assets =
            await response.json();

        tableBody.innerHTML = "";

        assets.forEach(asset => {

            const row =
                document.createElement(
                    "tr"
                );

            row.innerHTML = `
                <td>${asset.ASSET_TAG}</td>
                <td>${asset.CATEGORY}</td>
                <td>${asset.MANUFACTURER}</td>
                <td>${asset.STATUS}</td>

                <td>
                    <button
                    class="btn"
                    onclick="deleteAsset('${asset.ASSET_TAG}')">
                    Delete
                    </button>
                </td>
            `;

            tableBody.appendChild(
                row
            );
        });

    } catch (error) {

        console.error(error);
    }
}

/* ===========================
   ADD ASSET
=========================== */

async function addAsset() {

    const asset_tag =
        prompt("Asset Tag");

    if (!asset_tag) return;

    const category =
        prompt("Category");

    const manufacturer =
        prompt("Manufacturer");

    const status =
        prompt("Status");

    try {

        await fetch(
            `${API_URL}/assets`,
            {

                method: "POST",

                headers: {
                    "Content-Type":
                    "application/json"
                },

                body: JSON.stringify({
                    asset_tag,
                    category,
                    manufacturer,
                    status
                })
            }
        );

        alert(
            "Asset Added Successfully"
        );

        loadAssets();
        loadDashboard();

    } catch (error) {

        console.error(error);
    }
}

/* ===========================
   DELETE ASSET
=========================== */

async function deleteAsset(tag) {

    const ok =
        confirm(
            `Delete ${tag}?`
        );

    if (!ok) return;

    try {

        await fetch(
            `${API_URL}/assets/${tag}`,
            {
                method: "DELETE"
            }
        );

        alert(
            "Asset Deleted"
        );

        loadAssets();
        loadDashboard();

    } catch (error) {

        console.error(error);
    }
}

/* ===========================
   SEARCH
=========================== */

function searchAssets() {

    const input =
        document.getElementById(
            "searchInput"
        );

    if (!input) return;

    const filter =
        input.value.toUpperCase();

    const table =
        document.getElementById(
            "assetsTable"
        );

    const tr =
        table.getElementsByTagName(
            "tr"
        );

    for (
        let i = 1;
        i < tr.length;
        i++
    ) {

        let td =
            tr[i]
            .getElementsByTagName(
                "td"
            )[0];

        if (td) {

            let txtValue =
                td.textContent ||
                td.innerText;

            tr[i].style.display =
                txtValue
                .toUpperCase()
                .includes(filter)
                ? ""
                : "none";
        }
    }
}

/* ===========================
   OTHER MODULES
=========================== */

function addVendor() {

    alert(
        "Vendor Module"
    );
}

function addLocation() {

    alert(
        "Location Module"
    );
}

function generateReport() {

    alert(
        "Report Generated"
    );
}

function scheduleMaintenance(
    asset
) {

    alert(
        `Maintenance Scheduled for ${asset}`
    );
}

/* ===========================
   AUTO LOAD
=========================== */

document.addEventListener(
    "DOMContentLoaded",
    () => {

        loadDashboard();
        loadAssets();
    }
);