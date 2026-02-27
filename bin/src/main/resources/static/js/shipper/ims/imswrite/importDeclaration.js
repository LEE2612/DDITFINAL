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
    
    // 2. 기타 파일
    if (typeof FileManager !== 'undefined' && FileManager.getOtherFiles) {
        var otherFiles = FileManager.getOtherFiles();
        if (otherFiles && otherFiles.length > 0) {
            otherFiles.forEach(function(file) {
                formData.append('otherFiles', file);
                fileCount++;
            });
            console.log('  ✓ 기타 파일: ' + otherFiles.length + '개');
        }
    }
    
    console.log('✅ 총 ' + fileCount + '개 파일 추가 완료');
    return fileCount;
}

/* ========================================================================
   [Part 4] DB 전송 (Axios) - JSON 묶음 방식 수정본
   ======================================================================== */

async function submitDeclaration() {
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    console.log('🚀 수입신고서 제출 시작 (JSON Blob 방식)');
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    // 1. [순서 변경 완료] 첨부파일 필수 3종 유효성 검사를 최상단으로!
    if (typeof FileManager !== 'undefined') {
        if (!FileManager.validate()) {
            return; // 여기서 걸리면 알럿 뜨고 바로 중단됨
        }
    }
    
    // 2. 공통/결제/물품 텍스트 데이터 유효성 검사
    if (!validateAllSections()) {
        return;
    }
    
    // 3. 최종 확인 메시지
    if (!confirm("수입신고서를 제출하시겠습니까?")) {
        return;
    }
    
    try {
        // 4. 모든 텍스트 데이터 수집
        var importData = collectAllData();
        console.log('📊 수집된 텍스트 데이터:', importData); // 데이터 누락 확인용 로그
        
        // 5. FormData 생성 및 JSON Blob 패킹 (FileCountLimit 방지)
        var formData = new FormData();
        formData.append("data", new Blob([JSON.stringify(importData)], { 
            type: 'application/json' 
        }));
        
        // 6. 파일 통합 추가 (필수 3종 + 기타 파일)
        // [중요] 이 함수 하나로 모든 파일이 formData에 담깁니다.
        var fileCount = appendFilesToFormData(formData);
        console.log(`✓ 총 첨부 파일 개수: ${fileCount}개`);
		
        // 7. 서버 전송
        console.log('🌐 서버로 전송 중...');
        var response = await axios.post('/rest/import', formData);
        
        // 8. 성공 처리
        if ((response.data && response.data > 0) || response.status === 200) {
            alert('✅ 수입신고서가 성공적으로 제출되었습니다!');
            setTimeout(function() {
                window.location.href = '/client/ims/status/list';
            }, 1000);
        } else {
            throw new Error('서버 응답이 올바르지 않습니다.');
        }
        
    } catch (error) {
        console.error('❌ 전송 실패:', error);
        alert("전송 중 오류가 발생했습니다. 로그를 확인하세요.");
    }
}

/* ========================================================================
   [Part 5] 페이지 초기화
   ======================================================================== */

document.addEventListener('DOMContentLoaded', async function() {
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    console.log('📄 수입신고서 페이지 로드');
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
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