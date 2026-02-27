/* ========================================================================
   수입신고서 작성 페이지 JavaScript
   라이브러리: Axios
   ======================================================================== */

// "데이터가 없을 때만" 기본값으로 설정 (JSP 데이터 보호)
if (!window.USER_CONTEXT) {
    window.USER_CONTEXT = { memId: 0, memRole: 'GUEST' };
}


/**
 * 서버에 "나 누구야?" 하고 물어보는 함수
 */
async function fetchUserInfo() {
    console.log("🔍 전역 사용자 정보 확인 중...");
    
    // header.jsp에서 만들어준 window.USER_CONTEXT가 있는지 확인
    if (window.USER_CONTEXT && window.USER_CONTEXT.memId != 0) {
        console.log("✅ 사용자 인증됨:", window.USER_CONTEXT.memName);
        
        // 바로 자동완성 실행
        if (typeof autoFillImporterInfo === 'function') {
            autoFillImporterInfo(); 
        }
    } else {
        console.warn("로그인 정보가 없습니다 (Guest).");
        // 비로그인 상태 처리 (필요하다면)
    }
}

/* ========================================================================
   [Part 0] 내비게이션 (탭 전환)
   ======================================================================== */
function openTab(evt, sectionId) {
    var i, tabcontent, tablinks;
    
    // 1. 모든 섹션 숨기기
    tabcontent = document.getElementsByClassName("tab-content");
    for (i = 0; i < tabcontent.length; i++) {
        tabcontent[i].style.display = "none";
        tabcontent[i].classList.remove("active");
    }

    // 2. 모든 버튼 비활성화
    tablinks = document.getElementsByClassName("tab-btn");
    for (i = 0; i < tablinks.length; i++) {
        tablinks[i].className = tablinks[i].className.replace(" active", "");
    }

    // 3. 선택한 섹션만 표시
    var target = document.getElementById(sectionId);
    if (target) {
        target.style.display = "block";
        target.classList.add("active");
    }
    
    // 4. 클릭한 버튼 활성화
    if (evt && evt.currentTarget) {
        evt.currentTarget.className += " active";
    }
    
    console.log('📑 탭 전환: ' + sectionId);
}

/* ========================================================================
   [Part 1] 데이터 수집
   ======================================================================== */

/**
 * 모든 섹션 데이터 수집
 */
function collectAllData() {
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    console.log('📊 데이터 수집 시작');
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    var formData = {};
    
    // 1. Section1 (공통사항) - 19개 필드
    console.log('📋 Section1 데이터 수집...');
    
    // 이메일 통합
    var emailId = getElementValue('txtTaxpayerEmailId');
    var emailDomain = getElementValue('txtTaxpayerEmailDomain');
    if (emailId && emailDomain) {
        formData.email = emailId + '@' + emailDomain;
    }
    
    // Section1 필드
    var section1Fields = [
        'importerName', 'repName', 'telNo', 'bizRegNo', 'customsId', 'address',
        'overseasBizName', 'overseasCountry', 'importType', 'cargoMgmtNo',
        'vesselName', 'vesselNation', 'arrivalEstDate', 'bondedInDate',
        'originCountry', 'arrivalPort', 'blNo', 'awbNo'
    ];
    
    section1Fields.forEach(function(fieldName) {
        var value = getFieldValue(fieldName);
        if (value !== null) {
            formData[fieldName] = value;
        }
    });
    
    // transMode (라디오)
    var transMode = document.querySelector('input[name="transMode"]:checked');
    if (transMode) {
        formData.transMode = transMode.value;
    }
    
    console.log('  ✓ Section1: ' + section1Fields.length + '개 필드');
    
    // 2. Section2 (결제/세액) - 23개 필드
    console.log('💰 Section2 데이터 수집...');
    
    var section2Fields = [
        'writeDate', 'currencyCode', 'payAmount', 'invoiceNo', 'invoiceDate',
        'contractNo', 'contractDate', 'poNo', 'poDate', 'incoterms',
        'totalWeight', 'originCertYn', 'freightCurrency', 'freightAmt',
        'insuranceCurrency', 'insuranceAmt', 'addAmtCurrency', 'addAmt',
        'totalTaxBase', 'totalDuty', 'totalVat', 'totalTaxSum'
    ];
    
    section2Fields.forEach(function(fieldName) {
        var value = getFieldValue(fieldName);
        if (value !== null) {
            // 숫자 필드는 콤마 제거
            if (['payAmount', 'totalWeight', 'freightAmt', 'insuranceAmt', 
                 'addAmt', 'totalTaxBase', 'totalDuty', 'totalVat', 'totalTaxSum'].includes(fieldName)) {
                value = value.replace(/,/g, '');
            }
            formData[fieldName] = value;
        }
    });
    
    // 컨테이너 번호 수집
    if (typeof ContainerManager !== 'undefined' && ContainerManager.getData) {
        var containers = ContainerManager.getData();
        if (containers && containers.length > 0) {
            formData.contNo = containers[0].containerNo; // 첫 번째 컨테이너 번호
            console.log('  ✓ 컨테이너: ' + containers.length + '개 (첫번째: ' + formData.contNo + ')');
        }
    } else {
        // 대체 방법: name="containerNumbers" 직접 수집
        var containerInputs = document.querySelectorAll('input[name="containerNumbers"]');
        if (containerInputs.length > 0 && containerInputs[0].value.trim()) {
            formData.contNo = containerInputs[0].value.trim();
            console.log('  ✓ 컨테이너 (직접수집): ' + formData.contNo);
        }
    }
    
    console.log('  ✓ Section2: ' + section2Fields.length + '개 필드');
    
    // 3. Section3 (물품정보) - 14개 필드
    console.log('📦 Section3 데이터 수집...');
    
    var section3Fields = [
        'hsCode', 'taxType', 'itemNameDeclared', 'itemNameTrade',
        'modelName', 'qty', 'qtyUnit', 'unitPrice', 'totalAmount',
        'netWeight', 'taxBaseAmtItem', 'originCode', 'originMarkYn'
    ];
    
    section3Fields.forEach(function(fieldName) {
        var value = getFieldValue(fieldName);
        if (value !== null) {
            // 숫자 필드는 콤마 제거
            if (['qty', 'unitPrice', 'totalAmount', 'netWeight', 'taxBaseAmtItem'].includes(fieldName)) {
                value = value.replace(/,/g, '');
            }
            formData[fieldName] = value;
        }
    });
    
    // taxBaseType (라디오)
    var taxBaseType = document.querySelector('input[name="taxBaseType"]:checked');
    if (taxBaseType) {
        formData.taxBaseType = taxBaseType.value;
    }
    
    console.log('  ✓ Section3: ' + section3Fields.length + '개 필드');
    
    // 4. 시스템 필드
    formData.status = "심사대기";
    formData.memId = (window.USER_CONTEXT && window.USER_CONTEXT.memId) ? window.USER_CONTEXT.memId : 0;
    
    console.log('✅ 데이터 수집 완료');
    console.log('총 필드 수: ' + Object.keys(formData).length);
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    return formData;
}

/**
 * 필드 값 가져오기 (name 속성 기반)
 */
function getFieldValue(fieldName) {
    var element = document.querySelector('[name="' + fieldName + '"]');
    if (element) {
        return element.value.trim();
    }
    return null;
}

/**
 * 요소 값 가져오기 (ID 기반)
 */
function getElementValue(elementId) {
    var element = document.getElementById(elementId);
    if (element) {
        return element.value.trim();
    }
    return '';
}

/* ========================================================================
   [Part 2] 유효성 검사
   ======================================================================== */

/**
 * 전체 유효성 검사
 */
function validateAllSections() {
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    console.log('✔️ 유효성 검사 시작');
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    var isValid = true;
    
    // Section1 검사
    if (typeof validateSection1 === 'function') {
        console.log('  → Section1 검사...');
        if (!validateSection1()) {
            console.error('  ✗ Section1 검사 실패');
            isValid = false;
        } else {
            console.log('  ✓ Section1 검사 통과');
        }
    }
    
    // Section2 검사
    if (typeof validateSection2 === 'function') {
        console.log('  → Section2 검사...');
        if (!validateSection2()) {
            console.error('  ✗ Section2 검사 실패');
            isValid = false;
        } else {
            console.log('  ✓ Section2 검사 통과');
        }
    }
    
    // Section3 검사
    if (typeof validateSection3 === 'function') {
        console.log('  → Section3 검사...');
        if (!validateSection3()) {
            console.error('  ✗ Section3 검사 실패');
            isValid = false;
        } else {
            console.log('  ✓ Section3 검사 통과');
        }
    }
    
    if (isValid) {
        console.log('✅ 유효성 검사 통과');
    } else {
        console.error('❌ 유효성 검사 실패');
    }
    
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    return isValid;
}

/* ========================================================================
   [Part 3] 파일 수집
   ======================================================================== */

/**
 * FormData에 파일 추가
 */
function appendFilesToFormData(formData) {
    console.log('📎 파일 추가 시작');
    
    var fileCount = 0;
    
    // 1. 필수 증빙 파일
    var essentialFiles = [
        { id: 'fileInvoice', paramName: 'invoiceFile' },
        { id: 'filePackingList', paramName: 'packinglistFile' },
        { id: 'fileBL', paramName: 'blFile' }
    ];
    
    essentialFiles.forEach(function(fileInfo) {
        var fileInput = document.getElementById(fileInfo.id);
        if (fileInput && fileInput.files && fileInput.files[0]) {
            formData.append(fileInfo.paramName, fileInput.files[0]);
            fileCount++;
            console.log('  ✓ ' + fileInfo.paramName + ': ' + fileInput.files[0].name);
        }
    });
    
    // 2. 기타 파일 (수정된 부분)
    if (typeof FileManager !== 'undefined' && FileManager.getOtherFiles) {
        var otherFiles = FileManager.getOtherFiles();
        if (otherFiles && otherFiles.length > 0) {
            // 백엔드가 단일 MultipartFile(otherFile)만 받으므로 첫 번째 파일만 전송
            formData.append('otherFile', otherFiles[0]);
            fileCount++;
            console.log('  ✓ 기타 파일(otherFile): ' + otherFiles[0].name);
            
            // 만약 프론트에서 여러 개를 담았다면 경고 출력
            if (otherFiles.length > 1) {
                console.warn('⚠️ 백엔드 설정상 기타 파일은 1개만 전송됩니다.');
            }
        }
    }
    
    console.log('✅ 총 ' + fileCount + '개 파일 추가 완료');
    return fileCount;
}

/* ========================================================================
   [Part 4] DB 전송 (Axios) - 스피너 적용 및 연결 완료
   ======================================================================== */

async function submitDeclaration() {
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    console.log('🚀 수입신고서 제출 시작 (JSON Blob 방식)');
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    // 1. 첨부파일 유효성 검사
    if (typeof FileManager !== 'undefined' && FileManager.validate) {
        if (!FileManager.validate()) {
            return; 
        }
    }
    
    // 2. 텍스트 데이터 유효성 검사
    if (!validateAllSections()) {
        return;
    }
    
    // 3. 최종 확인
    if (!confirm("수입신고서를 제출하시겠습니까?")) {
        return;
    }
    
    // [수정됨] 로딩 스피너 시작 & 화면 잠금
    toggleLoading(true);
    
    try {
        // 4. 데이터 수집
        var importData = collectAllData();
        console.log('📊 수집된 텍스트 데이터:', importData);
        
        // 5. FormData 생성
        var formData = new FormData();
        formData.append("data", new Blob([JSON.stringify(importData)], { 
            type: 'application/json' 
        }));
        
        // 6. 파일 통합 추가
        var fileCount = appendFilesToFormData(formData);
        console.log(`✓ 총 첨부 파일 개수: ${fileCount}개`);
		
        // 7. 서버 전송
        console.log('🌐 서버로 전송 중...');
        var response = await axios.post('/rest/import', formData);
        
        // 8. 성공 처리
        if ((response.data && response.data > 0) || response.status === 200) {
            
            // [수정됨] 성공 시 스피너 유지하며 문구 변경
            const loadingText = document.querySelector('.loading-text');
            if(loadingText) loadingText.textContent = "제출 완료! 이동 중...";

            alert('✅ 수입신고서가 성공적으로 제출되었습니다!');
            
            setTimeout(function() {
                window.location.href = '/client/ims/status/list';
            }, 500);
        } else {
            throw new Error('서버 응답이 올바르지 않습니다.');
        }
        
    } catch (error) {
        // [수정됨] 에러 발생 시에만 로딩 끄기
        toggleLoading(false);

        console.error('❌ 전송 실패:', error);
        
        // 에러 메시지 디테일 처리
        let errorMsg = "전송 중 오류가 발생했습니다.";
        if (error.response && error.response.data) {
             errorMsg += "\n(" + (error.response.data.message || error.response.statusText) + ")";
        }
        alert(errorMsg);
    }
}

/* ========================================================================
   [Part 5] 페이지 초기화
   ======================================================================== */

document.addEventListener('DOMContentLoaded', async function() {
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    console.log('📄 수입신고서 페이지 로드');
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    // [수정됨] 로딩 스피너 HTML 생성 (이게 없으면 안 뜹니다!)
    initLoadingSpinner();
    
    await fetchUserInfo();
    
    // 1. Axios 확인
    if (typeof axios !== 'undefined') {
        console.log('✓ Axios 라이브러리 로드 완료');
    } else {
        console.error('❌ Axios 라이브러리가 로드되지 않았습니다!');
    }
    
    // 2. 탭 및 버튼 확인
    var firstTab = document.querySelector('.tab-btn');
    if (firstTab) firstTab.click();
    
    var submitButton = document.querySelector('button[onclick*="submitDeclaration"]');
    if (submitButton) console.log('✓ 제출 버튼 발견');
    
    console.log('✅ 페이지 초기화 완료');
});

/* ========================================================================
   [Part 6] 유틸리티 함수 (임시저장 기능 제거됨)
   ======================================================================== */

/**
 * 폼 초기화
 */
function resetForm() {
    if (!confirm('모든 입력 내용을 초기화하시겠습니까?\n\n이 작업은 되돌릴 수 없습니다.')) {
        return;
    }
    
    document.querySelectorAll('input:not([type="button"]):not([type="submit"]), select, textarea').forEach(function(element) {
        if (element.type === 'checkbox' || element.type === 'radio') {
            element.checked = false;
        } else if (element.type === 'file') {
            element.value = '';
        } else {
            element.value = '';
        }
    });
    
    ['nameInvoice', 'namePacking', 'nameBL'].forEach(function(id) {
        var span = document.getElementById(id);
        if (span) {
            span.textContent = '선택된 파일 없음';
            span.classList.remove('selected');
        }
    });
    
    alert('✅ 폼이 초기화되었습니다.');
}

/* ========================================================================
   [Part 7] 전역 함수 등록
   ======================================================================== */

// 전역에서 접근 가능하도록 window 객체에 등록
window.openTab = openTab;
window.submitDeclaration = submitDeclaration;
window.collectAllData = collectAllData;
window.validateAllSections = validateAllSections;
window.resetForm = resetForm;

console.log('✅ importBase.js 로드 완료');

/* ========================================================================
   [Part 8] UI 유틸리티 (로딩 스피너) - 동적 생성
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

function autoFill() {
    console.log("🚀 자동 입력 프로세스 시작...");

    // [최종 강화된 헬퍼 함수]
    function setVal(nameOrId, value) {
        // 1. name, id, 또는 name이 해당 문자열을 포함하는지(공격적 매칭) 순차 확인
        let el = document.querySelector(`[name="${nameOrId}"]`) || 
                 document.getElementById(nameOrId) ||
                 document.querySelector(`[name$="${nameOrId}"]`); // name이 'vo.importerName' 형태일 때 대응
        
        if (el) {
            if (el.type === 'radio') {
                // 라디오 버튼은 name과 value가 모두 맞아야 함
                const radio = document.querySelector(`input[name*="${nameOrId}"][value="${value}"]`);
                if (radio) radio.checked = true;
            } else if (el.tagName === 'SELECT') {
                el.value = value;
            } else {
                el.value = value;
            }
            
            // 핵심: 이벤트 강제 발생 (이게 없으면 화면에 값은 보이나 전송 시 빈값으로 나갈 수 있음)
            el.dispatchEvent(new Event('input', { bubbles: true }));
            el.dispatchEvent(new Event('change', { bubbles: true }));
            console.log(`✅ 입력 성공: ${nameOrId}`);
        } else {
            // 찾지 못한 경우 콘솔에 남겨서 디버깅 용이하게 함
            console.warn(`❌ 필드 없음: ${nameOrId}`);
        }
    }

    // --- 데이터 세트 ---
    const testData = {
        'importNumber': 'IMP-2026-TEST-001',
        'importerName': '(주)테스트컴퍼니',
        'repName': '홍길동',
        'telNo': '010-1234-5678',
        'bizRegNo': '1234567890',
        'customsId': 'P123456789012',
        'address': '서울시 강남구 테헤란로 123',
        'overseasBizName': 'Global Export Ltd.',
        'overseasCountry': 'US',
        'importType': '21', 
        'cargoMgmtNo': '26ABC123456789',
        'transMode': '10', 
        'vesselName': 'Sunny Ho',
        'vesselNation': 'US',
        'arrivalEstDate': '2026-02-15',
        'bondedInDate': '2026-02-16',
        'originCountry': 'US',
        'arrivalPort': 'BUSAN',
        'blNo': 'BL-TEST-001',
        'writeDate': '2026-02-05',
        'currencyCode': 'USD',
        'payAmount': '10000',
        'invoiceNo': 'INV-001',
        'invoiceDate': '2026-02-01',
        'contractNo': 'CTR-001',
        'incoterms': 'CIF',
        'totalWeight': '1000',
        'originCertYn': 'Y',
        'freightAmt': '500',
        'insuranceAmt': '100',
        'totalTaxBase': '13000000',
        'totalDuty': '1040000',
        'totalVat': '1404000',
        'totalTaxSum': '2444000',
        'hsCode': '8471.30.0000',
        'itemNameDeclared': 'Laptop Computer',
        'qty': '10',
        'unitPrice': '1000',
        'totalAmount': '10000',
        'qtyUnit': 'EA',
        // [추가 요청: 통화 설정 - KRW]
        'freightCurrency': 'KRW',      // 운임료 통화
        'insuranceCurrency': 'KRW',    // 보험료 통화
        'addAmtCurrency': 'KRW',       // 가산금액 통화
        // [주문/계약 정보 - 추가 항목]
        'poNo': 'PO-2026-ABC-01',         // 구매주문서 번호
        'contractDate': '2026-02-01',     // 계약일자
        'poDate': '2026-02-05',           // 구매주문일
        'invoiceNo': 'INV-2026-001',
        'originMarkYn': 'Y',              // 원산지표시 유무 (Y/N)
        'netWeight': '450',             // 순중량
        'totalWeight': '500',             // 총중량
        'taxBaseAmtItem': '35000000',     // 과세가격 (물품별)
        'totalTaxBase': '35000000',       // 과세가격 (총합계)
        'itemNameTrade': 'Premium Gaming Monitor', // 거래품명
        'modelName': 'G-MASTER-32',       // 모델(규격)
        'taxType': 'A',                   // 관세구분 (A: 기본관세)
        'addAmt': '2000',              // 가산금액 (금액)
        'originCode': 'US'               // 원산지 코드
    };

    // 일괄 입력
    Object.keys(testData).forEach(key => setVal(key, testData[key]));

    // 이메일 특수 처리
    const emailId = document.getElementById('txtTaxpayerEmailId');
    const emailDomain = document.getElementById('txtTaxpayerEmailDomain');
    if(emailId) emailId.value = 'testuser';
    if(emailDomain) emailDomain.value = 'company.com';

}