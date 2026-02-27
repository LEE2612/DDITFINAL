/* ========================================================================
   수출신고서 작성 페이지 JavaScript
   (수입신고서 UX/Logic 100% 동기화 버전)
   라이브러리: Axios
   ======================================================================== */

/** 
 데이터 바인딩
*/
const FIELD_MAPPING = {
    // [공통사항 1]
    'exporterName': 'txtExporterName',
    'repName': 'txtExporterRep',
    'bizRegNo': 'txtBizRegNo',
    'buyerIdNo': 'txtExporterIdNo',
    'customsId': 'txtExporterCustomsCode',
    'buyerName': 'txtBuyerName',
    'buyerAddress': 'txtBuyerCode',
    'dclType': 'selDclType',
    'transMode': 'selTransMode',
    'exportKind': 'selExportKind',
    'paymentMethod': 'selPaymentMethod',
    'incoterms': 'selIncoterms',
    'destCountry': 'txtDestCountry',
    'loadingPort': 'txtLoadPort',
    'transportMode': 'selTransportMode',
    'containerMode': 'selContainerMode',
    'goodsLoc': 'txtGoodsLoc',
    'goodsType': 'selGoodsType',
    'refundApplicant': 'selRefundApplicant',

    // [공통사항 2]
    'exchangeRate': 'txtExchangeRate',
    'currencyCode': 'selCurrencyCode',
    'payAmount': 'txtPaymentAmount',
    'freightAmt': 'txtFreightKRW',
    'insuranceAmt': 'txtInsuranceKRW',
    'cargoMgmtNo': 'txtCargoMgmtNo',
    'bondedRepName': 'txtBondedReporter',
    'carrierName': 'txtCarrierCode',
    'vesselName': 'txtVesselName',
    'loadingLoc': 'txtLoadBondedArea',
    'contNo': 'txtContNo',             // 🚩 JSP의 input id="txtContNo"와 일치해야 함

    // [물품정보]
    'invoiceNo': 'txtInvoiceNo',
    'hsCode': 'txtHsCode',
    'itemNameDeclared': 'txtGoodsDesc',
    'itemNameTrade': 'txtTradeName',
    'brandName': 'txtBrandName',
    'modelName': 'txtModelSpec',
    'qty': 'txtQty',
    'qtyUnit': 'selQtyUnit',
    'unitPrice': 'txtUnitPrice',
    'totalDeclAmt': 'txtAmount',
    'totalWeight': 'txtNetWeight',
    'totalPackCnt': 'txtPackageQty',
    'originCountry': 'txtOriginCountry',
    
    // [추가된 원산지 필드 - DTO와 매칭]
    'originCriteria': 'selOriginCriteria', // 🚩 JSP에 이 ID를 가진 select가 있어야 함
    'originMarkYn': 'selOriginMarkYn',     // 🚩 JSP에 이 ID를 가진 select가 있어야 함
    'originCertType': 'selOriginCertType',  // 🚩 JSP에 이 ID를 가진 select가 있어야 함
    
    // [DB 필수 필드 추가 항목]
    'invoiceSign': 'selInvoiceSign',    // 🚩 추가됨 (인보이스 서명여부)
    'attachYn': 'txtAttachYn'          // 🚩 추가됨 (첨부파일 여부)
};

/* ========================================================================
   [추가] 필수 입력값 검증 로직
   ======================================================================== */
function validateExportData(data) {
	const missingFields = [];

	// 1. 텍스트 및 선택 필드 검증 대상 정의 (DTO 키 : 화면 표시 명칭)
	const requiredFields = {
		'exporterName': '수출자 상호',
		'repName': '대표자 성명',
		'bizRegNo': '사업자등록번호',
		'customsId': '통관고유부호',
		'buyerName': '구매자 상호',
		'destCountry': '목적국',
		'loadingPort': '적재항',
		'incoterms': '인코텀즈',
		'currencyCode': '통화코드',
		'payAmount': '결제금액',
		'hsCode': 'HS Code',
		'itemNameDeclared': '수출물품명',
		'qty': '수량',
		'unitPrice': '단가'
	};

	// 필드 값 체크
	for (const [key, label] of Object.entries(requiredFields)) {
		if (!data[key] || data[key].toString().trim() === "" || data[key] === "0") {
			missingFields.push(label);
		}
	}

	// 2. 필수 첨부파일 체크 (ID 기준)
	const essentialFiles = {
		'fileInvoice': '인보이스 (Invoice)',
		'filePackingList': '패킹리스트 (Packing List)',
		'fileBL': '선하증권 (B/L)'
	};

	for (const [id, label] of Object.entries(essentialFiles)) {
		const fileInput = document.getElementById(id);
		if (!fileInput || !fileInput.files || fileInput.files.length === 0) {
			missingFields.push(label);
		}
	}

	if (missingFields.length > 0) {
		alert("다음 필수 항목을 입력하거나 첨부해주세요:\n\n- " + missingFields.join("\n- "));

		// [보너스] 첫 번째 누락된 항목이 있는 탭으로 자동 이동
		focusFirstMissingField(missingFields[0]);
		return false;
	}

	return true;
}

// 누락된 필드가 속한 탭을 찾아 활성화해주는 함수
function focusFirstMissingField(label) {
	// 화면의 모든 label 또는 th를 뒤져서 해당 텍스트를 가진 요소의 부모 탭을 찾음
	const elements = document.querySelectorAll('th, label');
	for (let el of elements) {
		if (el.textContent.includes(label)) {
			const tabPane = el.closest('.tab-content');
			if (tabPane) {
				const sectionId = tabPane.id;
				// 탭 버튼 클릭 이벤트 시뮬레이션
				const tabButtons = document.querySelectorAll('.tab-header .tab-btn');
				const indexMap = { 'section1': 0, 'section2': 1, 'section3': 2, 'section4': 3 };
				if (tabButtons[indexMap[sectionId]]) {
					tabButtons[indexMap[sectionId]].click();
				}
			}
			break;
		}
	}
}

/* ========================================================================
   [Part 0] 네비게이션 & 탭 UI
   ======================================================================== */
function openTab(evt, sectionId) {
	var i, tabcontent, tablinks;

	// 1. 모든 섹션 숨기기
	tabcontent = document.getElementsByClassName("tab-content");
	for (i = 0; i < tabcontent.length; i++) {
		tabcontent[i].style.display = "none";
		tabcontent[i].classList.remove("active");
	}

	// 2. 모든 탭 버튼 비활성화
	tablinks = document.getElementsByClassName("tab-btn");
	for (i = 0; i < tablinks.length; i++) {
		tablinks[i].className = tablinks[i].className.replace(" active", "");
	}

	// 3. 선택한 섹션 표시
	var target = document.getElementById(sectionId);
	if (target) {
		target.style.display = "block";
		target.classList.add("active");
	}

	// 4. 클릭한 버튼 활성화
	if (evt && evt.currentTarget) {
		evt.currentTarget.className += " active";
	}
}

/* ========================================================================
   [Part 1] 데이터 수집 (JSON Blob 방식)
   ======================================================================== */
function collectAllData() {
	console.log('📊 전체 데이터 수집 시작...');
	var formData = {};

	// 1. .tab-content 안에 있는 모든 입력 요소 선택
	const inputs = document.querySelectorAll('.tab-content input:not([type="file"]), .tab-content select, .tab-content textarea');

	inputs.forEach(el => {
		var key = el.name || el.id;
		if (key) {
			var value = el.value.trim();

			// 숫자/금액 관련 키워드 처리 (콤마 제거)
			if (/Amt|Price|Qty|Weight|Rate|Amount/i.test(key)) {
				value = value.replace(/,/g, ''); 

				// Integer 타입 필드: 소수점 버림
				if (['payAmount', 'totalDeclAmt', 'totalPackCnt', 'qty'].includes(key)) {
					// 문자열이 비어있으면 "0"으로, 아니면 정수로 변환 후 문자열로
					value = value === "" ? "0" : String(Math.floor(parseFloat(value) || 0));
				}
				// Double/Float 타입: 그대로 유지 (없으면 "0")
				else {
					if (value === "") value = "0";
				}
			}

			if (value !== "") formData[key] = value;
		}
	});

	// 🚩 단일 컨테이너 번호 명시적 수집
    const contInput = document.getElementById('txtContNo');
    if (contInput) {
        formData.contNo = contInput.value.trim() || "N/A";
    }

	formData.status = "WAITING";

    // memId를 80으로 강제 고정 (테스트용)
    formData.memId = (window.USER_CONTEXT && window.USER_CONTEXT.memId) ? window.USER_CONTEXT.memId : 0;

    console.log(`👤 작성자 ID 설정 완료: ${formData.memId}`);
	console.log('✅ 수집된 데이터:', formData);
	return formData;
}

/* ========================================================================
   [Part 2] 컨테이너 관리자 (ContainerManager)
   ======================================================================== */
var ContainerManager = (function() {
	'use strict';

	const MAX_CONTAINERS = 50;
	const TABLE_BODY_ID = 'containerListBody'; // exportCommon2.jsp와 일치해야 함
	const COUNT_ID = 'containerCount';

	function getTbody() { return document.getElementById(TABLE_BODY_ID); }

	function reindex() {
		const tbody = getTbody();
		if (!tbody) return;
		const rows = tbody.querySelectorAll('tr');
		rows.forEach((row, index) => {
			const idxCell = row.querySelector('.row-index');
			if (idxCell) idxCell.textContent = index + 1;
		});
		updateCount(rows.length);
	}

	function updateCount(count) {
		const span = document.getElementById(COUNT_ID);
		if (span) span.textContent = count;
	}

	return {
		// 행 추가
		addRow: function() {
			const tbody = getTbody();
			if (!tbody) return;

			if (tbody.rows.length >= MAX_CONTAINERS) {
				alert('최대 ' + MAX_CONTAINERS + '개까지만 추가 가능합니다.');
				return;
			}

			const tr = document.createElement('tr');
			tr.innerHTML = `
                <td style="text-align: center;"><input type="checkbox" name="containerRowCheck" /></td>
                <td class="text-center row-index"></td>
                <td>
                    <input type="text" name="containerNumbers" class="w-full border-none" 
                           placeholder="컨테이너 번호 (11자리)" maxlength="11" 
                           style="width:100%; border:0; text-align:center; background:transparent;" />
                </td>
            `;
			tbody.appendChild(tr);
			reindex();
		},

		// 행 삭제
		deleteRow: function() {
			const tbody = getTbody();
			if (!tbody) return;
			const checkboxes = tbody.querySelectorAll('input[name="containerRowCheck"]:checked');

			if (checkboxes.length === 0) {
				alert('삭제할 행을 선택해주세요.');
				return;
			}

			if (confirm('선택된 ' + checkboxes.length + '개의 행을 삭제하시겠습니까?')) {
				checkboxes.forEach(chk => chk.closest('tr').remove());
				reindex();
			}
		},

		// 전체 선택/해제
		toggleAll: function(masterCheckbox) {
			const checkboxes = document.querySelectorAll('input[name="containerRowCheck"]');
			checkboxes.forEach(chk => chk.checked = masterCheckbox.checked);
		},

		// 데이터 반환
		getData: function() {
			const list = [];
			const inputs = document.querySelectorAll('input[name="containerNumbers"]');
			inputs.forEach((input, index) => {
				if (input.value.trim()) {
					list.push({ sequence: index + 1, containerNo: input.value.trim() });
				}
			});
			return list;
		},

		init: function() {
			reindex();
		}
	};
})();

/* ========================================================================
   [Part 3] 파일 관리자 (FileManager) - 필수/기타 파일 완벽 검증 버전
   ======================================================================== */
var FileManager = (function() {
    'use strict';

    var otherFilesList = [];
    const MAX_FILE_SIZE = 10 * 1024 * 1024; // 10MB (바이트 단위)
    
    // 허용 확장자 리스트 (소문자 기준)
    const ALLOWED_EXTENSIONS = ['pdf', 'jpg', 'jpeg', 'png', 'xlsx', 'xls', 'doc', 'docx', 'ppt', 'pptx', 'hwp'];

    // [헬퍼] 파일 크기 포맷팅
    function formatFileSize(bytes) {
        if (bytes === 0) return '0 Bytes';
        var k = 1024;
        var sizes = ['Bytes', 'KB', 'MB', 'GB'];
        var i = Math.floor(Math.log(bytes) / Math.log(k));
        return Math.round(bytes / Math.pow(k, i) * 100) / 100 + ' ' + sizes[i];
    }

    // [헬퍼] 통합 유효성 검사 함수 (확장자 + 크기)
    // 리턴값: true(통과), false(실패)
    function validateFile(file) {
        if (!file) return false;

        console.log(`🔍 파일 검사: ${file.name} (${formatFileSize(file.size)})`);

        // 1. 확장자 검사
        const fileName = file.name;
        const lastDotIndex = fileName.lastIndexOf('.');
        
        if (lastDotIndex === -1) {
            alert(`확장자가 없는 파일은 업로드할 수 없습니다.\n파일명: ${fileName}`);
            return false;
        }

        const ext = fileName.substring(lastDotIndex + 1).toLowerCase();
        
        if (!ALLOWED_EXTENSIONS.includes(ext)) {
            alert(`[업로드 불가] 지원하지 않는 파일 형식입니다.\n\n- 파일명: ${fileName}\n- 형식: .${ext}\n\n(허용: pdf, jpg, png, xlsx, docx 등)`);
            return false;
        }

        // 2. 용량 검사
        if (file.size > MAX_FILE_SIZE) {
            alert(`[용량 초과] 파일 크기는 10MB를 넘을 수 없습니다.\n\n- 현재 크기: ${formatFileSize(file.size)}`);
            return false;
        }

        return true;
    }

    // 기타 파일 테이블 렌더링
    function renderOtherFiles() {
        const tbody = document.getElementById('fileTableBody');
        if (!tbody) return;

        tbody.innerHTML = '';

        if (otherFilesList.length === 0) {
            tbody.innerHTML = '<tr id="emptyFileRow"><td colspan="6" style="text-align: center; padding: 20px; color: #999;">등록된 기타 첨부파일이 없습니다.</td></tr>';
            return;
        }

        otherFilesList.forEach((file, index) => {
            const tr = document.createElement('tr');
            const fileExt = file.name.split('.').pop().toUpperCase();
            tr.innerHTML = `
                <td style="text-align:center"><input type="checkbox" name="fileRowCheck"></td>
                <td style="text-align:center">${index + 1}</td>
                <td style="text-align:center">기타</td>
                <td style="text-align:center"><span style="color: #0f4c81; font-weight: 600;">${fileExt}</span></td>
                <td style="text-align: left; padding-left: 15px;">${file.name}</td>
                <td style="text-align:center">${formatFileSize(file.size)}</td>
            `;
            tbody.appendChild(tr);
        });
    }

    return {
        // [수정됨] 1. 필수 증빙 파일 업데이트 (유효성 검사 적용)
        updateEssentialFile: function(input, displayId) {
            const displaySpan = document.getElementById(displayId);
            if (!displaySpan) return;

            // 파일 선택을 취소한 경우 (파일 없음)
            if (!input.files || input.files.length === 0) {
                displaySpan.textContent = '선택된 파일 없음';
                displaySpan.classList.remove('selected');
                displaySpan.style.color = '#666';
                return;
            }

            const file = input.files[0];

            // ★★★ 여기서 유효성 검사를 수행합니다 ★★★
            if (!validateFile(file)) {
                console.warn('❌ 필수 파일 유효성 검사 실패:', file.name);
                
                input.value = ''; // 1. 파일 선택 초기화 (중요!)
                
                // 2. UI 에러 표시
                displaySpan.textContent = '파일 형식이 올바르지 않습니다.';
                displaySpan.classList.remove('selected');
                displaySpan.style.color = 'red'; 
                return; 
            }

            // 검사 통과 시 UI 업데이트
            console.log('✅ 필수 파일 등록 성공:', file.name);
            displaySpan.textContent = file.name + ' (' + formatFileSize(file.size) + ')';
            displaySpan.style.color = "#0f4c81";
            displaySpan.classList.add('selected');
        },

        // 2. 기타 파일 처리
        handleFiles: function(files) {
            const fileInput = document.getElementById('fileInput');
            
            if (files.length === 0) return;

            const file = files[0]; 

            // ★★★ 기타 파일 유효성 검사 ★★★
            if (!validateFile(file)) {
                console.warn('❌ 기타 파일 유효성 검사 실패:', file.name);
                if (fileInput) fileInput.value = ''; // 초기화
                return;
            }

            console.log('📂 기타 파일 리스트 추가:', file.name);
            otherFilesList = [file]; 
            renderOtherFiles();

            if (fileInput) fileInput.value = '';
        },

        // 파일 삭제
        deleteSelected: function() {
            const checkboxes = document.querySelectorAll('input[name="fileRowCheck"]:checked');
            if (checkboxes.length === 0) {
                alert("삭제할 파일을 선택하세요.");
                return;
            }

            if (confirm("선택한 파일을 삭제하시겠습니까?")) {
                otherFilesList = [];
                renderOtherFiles();
                const masterChk = document.querySelector('input[onclick*="FileManager.toggleAll"]');
                if (masterChk) masterChk.checked = false;
            }
        },

        toggleAll: function(source) {
            document.querySelectorAll('input[name="fileRowCheck"]').forEach(cb => cb.checked = source.checked);
        },

        getOtherFiles: function() {
            return otherFilesList;
        },

        init: function() {
            const dropZone = document.getElementById('dropZone');
            const fileInput = document.getElementById('fileInput');

            if (dropZone && fileInput) {
                ['dragenter', 'dragover', 'dragleave', 'drop'].forEach(e => {
                    dropZone.addEventListener(e, ev => { ev.preventDefault(); ev.stopPropagation(); });
                });
                dropZone.addEventListener('dragover', () => dropZone.classList.add('drag-over'));
                dropZone.addEventListener('dragleave', () => dropZone.classList.remove('drag-over'));
                
                dropZone.addEventListener('drop', ev => {
                    dropZone.classList.remove('drag-over');
                    this.handleFiles(ev.dataTransfer.files);
                });

                dropZone.addEventListener('click', () => fileInput.click());
                
                fileInput.addEventListener('change', function() {
                    FileManager.handleFiles(this.files);
                });
            }
        }
    };
})();

/* ========================================================================
   [Part 4] 서버 전송 (Axios) - 스피너 적용 버전
   ======================================================================== */
async function submitDeclaration(type) {
    var msg = (type === 'SUBMIT') ? "수출신고서를 전송하시겠습니까?" : "저장하시겠습니까?";
    
    // 1. 데이터 수집 및 유효성 검사 (전송 전 수행)
    const exportData = collectAllData();

    // 유효성 검사 실행
    if (!validateExportData(exportData)) {
        return; 
    }

    if (!confirm(msg)) return;

    // [추가됨] 로딩 스피너 시작 & 버튼 중복 클릭 방지
    toggleLoading(true);

    try {
        // 2. FormData 생성
        const formData = new FormData();

        // [핵심] JSON 데이터를 Blob으로 포장
        formData.append("data", new Blob([JSON.stringify(exportData)], {
            type: "application/json"
        }));

        // 3. 파일 추가
        const appendFile = (id, paramName) => {
            const el = document.getElementById(id);
            if (el && el.files[0]) formData.append(paramName, el.files[0]);
        };

        appendFile('fileInvoice', 'invoiceFile');
        appendFile('filePackingList', 'packinglistFile'); // 소문자 l 주의
        appendFile('fileBL', 'blFile');

        // 기타 파일 추가
        const otherFiles = FileManager.getOtherFiles();
        otherFiles.forEach(f => formData.append('otherFile', f)); 

        // 4. 전송
        console.log('🌐 서버로 전송 중...');
        const response = await axios.post('/rest/export', formData, {
            headers: {
                'Content-Type': 'multipart/form-data'
            }
        });

        // 5. 성공 처리
        if (response.status === 200) {
            // 성공 시 스피너 유지 + 문구 변경
            const loadingText = document.querySelector('.loading-text');
            if(loadingText) loadingText.textContent = "처리 완료! 이동 중...";

            alert("✅ 정상적으로 처리되었습니다.");
            
            setTimeout(function() {
                location.href = "/client/exp/status/list";
            }, 500);
        } else {
            throw new Error("서버 응답이 올바르지 않습니다.");
        }
    } catch (err) {
        // [추가됨] 에러 발생 시에만 로딩 끄기
        toggleLoading(false);
        
        console.error("전송 에러 상세:", err.response);
        const errMsg = err.response && err.response.data && err.response.data.message 
                       ? err.response.data.message 
                       : err.message;
        alert("❌ 전송 실패: " + errMsg);
    }
}

/* ========================================================================
   [Part 5] 초기화 및 이벤트 바인딩
   ======================================================================== */
document.addEventListener('DOMContentLoaded', function() {
	console.log('🚀 Export Page Loaded');

	// [추가됨] 로딩 스피너 생성
    initLoadingSpinner();

	// 매니저 초기화
	ContainerManager.init();
	FileManager.init();
	
	// 물품정보 자동계산 (단가 * 수량)
	const txtQty = document.getElementById('txtQty');
	const txtUnitPrice = document.getElementById('txtUnitPrice');

	function calcAmount() {
		const q = parseFloat(txtQty.value.replace(/,/g, '')) || 0;
		const p = parseFloat(txtUnitPrice.value.replace(/,/g, '')) || 0;
		const amt = document.getElementById('txtAmount');
		if (amt) amt.value = (q * p).toFixed(2); // 소수점 2자리
	}

	if (txtQty) txtQty.addEventListener('blur', calcAmount);
	if (txtUnitPrice) txtUnitPrice.addEventListener('blur', calcAmount);
});

/**
 * 수출신고 상세 데이터를 화면에 바인딩
 */
function bindExportDetailData(data) {
	console.log("🔍 수출신고 데이터 바인딩 시작", data);

	// 1. 일반 필드 바인딩
	for (const [dtoKey, htmlId] of Object.entries(FIELD_MAPPING)) {
		const element = document.getElementById(htmlId);
		if (element && data[dtoKey] !== undefined && data[dtoKey] !== null) {
			element.value = data[dtoKey];
		}
	}

	// 2. 컨테이너 목록 바인딩 (리스트 형태)
	// DTO나 서버 응답 객체에 containerList가 있다고 가정
	if (data.containerList && Array.isArray(data.containerList)) {
		const tbody = document.getElementById('containerListBody');
		tbody.innerHTML = ''; // 기존 행 삭제

		data.containerList.forEach((item, index) => {
			ContainerManager.addRow(); // 행 생성
			const rows = tbody.querySelectorAll('tr');
			const lastRow = rows[rows.length - 1];
			const input = lastRow.querySelector('input[name="containerNumbers"]');
			if (input) {
				input.value = item.containerNo || '';
			}
		});
		ContainerManager.init(); // 인덱스 및 카운트 재정렬
	}
}

// 전역 함수 매핑 (HTML onclick 지원)
window.openTab = openTab;
window.submitDeclaration = submitDeclaration;
window.ContainerManager = ContainerManager;
window.FileManager = FileManager;

/* ========================================================================
   [Part 6] UI 유틸리티 (로딩 스피너) - 동적 생성
   ======================================================================== */

/**
 * 로딩 스피너 HTML/CSS 초기화 (페이지 로드 시 1회 실행)
 */
function initLoadingSpinner() {
    // 1. 스타일이 이미 있는지 확인 후 없으면 추가
    if (!document.getElementById('spinner-style')) {
        const style = document.createElement('style');
        style.id = 'spinner-style';
        style.innerHTML = `
            #loadingOverlay {
                display: none;
                position: fixed;
                top: 0; left: 0;
                width: 100%; height: 100%;
                background: rgba(0, 0, 0, 0.5);
                z-index: 9999;
                justify-content: center;
                align-items: center;
                flex-direction: column;
            }
            .spinner {
                border: 5px solid #f3f3f3;
                border-top: 5px solid #3498db;
                border-radius: 50%;
                width: 50px; height: 50px;
                animation: spin 1s linear infinite;
                margin-bottom: 15px;
            }
            .loading-text {
                color: white;
                font-weight: bold;
                font-size: 16px;
            }
            @keyframes spin {
                0% { transform: rotate(0deg); }
                100% { transform: rotate(360deg); }
            }
        `;
        document.head.appendChild(style);
    }

    // 2. 오버레이 요소가 없으면 body에 추가
    if (!document.getElementById('loadingOverlay')) {
        const overlay = document.createElement('div');
        overlay.id = 'loadingOverlay';
        overlay.innerHTML = `
            <div class="spinner"></div>
            <div class="loading-text">처리 중입니다...</div>
        `;
        document.body.appendChild(overlay);
    }
}

/**
 * 로딩 화면 제어 함수
 * @param {boolean} isShow - true: 보이기, false: 숨기기
 */
function toggleLoading(isShow) {
    const overlay = document.getElementById('loadingOverlay');
    if (overlay) {
        overlay.style.display = isShow ? 'flex' : 'none';
    }
}

function autoFillExport() {
    console.log("🚀 수출신고서 자동 입력 시작 (JSP 섹션 최적화)");

    function setVal(id, value) {
        const el = document.getElementById(id);
        if (el) {
            let finalValue = value;

            // [요청사항] 환율, 총중량, 포장개수 소수점 버림 처리
            if (['txtExchangeRate', 'txtNetWeight', 'txtPackageQty'].includes(id)) {
                finalValue = Math.floor(parseFloat(value) || 0).toString();
            }

            if (el.tagName === 'SELECT') {
                el.value = finalValue;
            } else {
                el.value = finalValue;
            }

            // 이벤트 트리거
            el.dispatchEvent(new Event('input', { bubbles: true }));
            el.dispatchEvent(new Event('change', { bubbles: true }));
            el.dispatchEvent(new Event('blur', { bubbles: true }));
            console.log(`✅ 입력 성공: ${id} -> ${finalValue}`);
        } else {
            console.warn(`❌ 필드 없음(ID확인): ${id}`);
        }
    }

    // --- JSP 소스 기반 데이터 세트 ---
    const exportData = {
        // [Section 1: 공통사항1]
        'txtExporterName': '(주)이화주테스트',
        'txtExporterRep': '이화주',
        'txtBizRegNo': '1234567890',
        'txtExporterIdNo': '9876543210',
        'txtExporterCustomsCode': 'P123456789012',
        'txtBuyerName': 'GLOBAL BUYER CO.',
        'txtBuyerCode': '101 Trade St, New York, US',
        'selDclType': 'P',               // 신고구분: P(P/L)
        'selTransMode': '11',           // 거래구분: 11(일반수출)
        'selExportKind': 'A',           // 수출종류: A(일반)
        'selPaymentMethod': 'TT',       // 결제방법: TT(송금)
        'selIncoterms': 'FOB',          // 인도조건: FOB
        'txtDestCountry': 'US',
        'txtLoadPort': 'KRPUS',
        'selTransportMode': '10',       // 운송수단: 10(선박)
        'selContainerMode': 'FCL',      // 운송용기: FCL(컨테이너)
        'txtGoodsLoc': '부산광역시 강서구 보세구역 123',
        'selGoodsType': 'N',            // 물품상태: N(신품)
        'selRefundApplicant': '1',      // 환급신청인: 1(수출자)

        // [Section 2: 공통사항2]
        'txtExchangeRate': '1345.89',   // 적용환율 (입력 시 1345로 변환됨)
        'selExchangeCurr': 'USD',
        'selCurrencyCode': 'USD',
        'txtPaymentAmount': '25000',
        'txtFreightKRW': '850000',
        'txtInsuranceKRW': '35000',
        'selContainerInd': 'Y',         // 컨테이너적입여부: Y(적입)
        'txtCargoMgmtNo': '26EXP' + Math.floor(Math.random() * 100000),
        'txtBondedReporter': '김관세사',
        'txtCarrierCode': 'HMM',        // 🚩 [추가됨] 선박회사(항공사)
        'txtVesselName': 'PACIFIC STAR',
        'txtLoadBondedArea': '03077005',

        // [Section 3: 물품정보]
        'txtInvoiceNo': 'INV-2026-02-20',
        'txtHsCode': '8517.13.0000',
        'txtGoodsDesc': 'SMART PHONE',
        'txtTradeName': 'GALAXY S26 ULTRA',
        'txtBrandName': 'SAMSUNG',
        'txtModelSpec': 'SM-G999-SPEC',
        'txtQty': '50',
        'selQtyUnit': 'EA',
        'txtUnitPrice': '500',
        'txtAmount': '25000',
        'txtNetWeight': '125.75',       // 총중량 (입력 시 125로 변환됨)
        'txtPackageQty': '5.2',         // 포장개수 (입력 시 5로 변환됨)
        'txtOriginCountry': 'KR',
        'selOriginCriteria': 'X',       // 결정기준: X(비대상)
        'selOriginMarkYn': 'Y',         // 표시여부: Y(표시)
        'selOriginCertType': 'N',       // 발급구분: N(미발급)
        'selInvoiceSign': 'Y',          // 인보이스 서명: Y
        'txtAttachYn': 'N'
    };

    // 데이터 일괄 실행
    Object.keys(exportData).forEach(key => setVal(key, exportData[key]));

}