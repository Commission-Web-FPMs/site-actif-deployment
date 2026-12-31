{{- define "backend.settings" -}}
securityContext:
  allowPrivilegeEscalation: false
  capabilities: {drop: ["ALL"]}
  readOnlyRootFilesystem: true
envFrom:
  - secretRef: {name: backend-credentials}
env:
  - name: PUBLIC_BASE_URL
    value: {{ printf "https://%s" .Values.hostname | quote }}
  - name: OIDC_ISSUER
    value: {{ printf "https://auth.fede.fpms.ac.be/application/o/%s/" .Release.Namespace | quote }}
  - name: OIDC_CLIENT_ID
    value: {{ .Release.Namespace | quote }}
  - name: ACTIF_VALIDATION
    value: "true"
  - name: ACTIF_PUBLIC_LIVE
    value: "true"
  {{- if .Values.reviewDatabase }}
  {{- if or (ne .Release.Namespace "site-actif-main") (not (regexMatch "^actif_review_[0-9]{8}$" .Values.reviewDatabase)) }}
    {{- fail "Only a dedicated review copy is permitted on MAIN" }}
  {{- end }}
  - name: ACTIF_REVIEW_DATABASE
    value: {{ .Values.reviewDatabase | quote }}
  {{- end }}
  - name: MAIL_SUPPRESS_SEND
    value: "true"
  {{- if eq .Chart.Name "site-cap" }}
  - name: DATA_DIR
    value: /data
  {{- end }}
resources:
  requests: {cpu: 40m, memory: 96Mi}
  limits: {cpu: 500m, memory: 256Mi}
volumeMounts:
  - {name: tmp, mountPath: /tmp}
  {{- if eq .Chart.Name "site-cap" }}
  - {name: data, mountPath: /data}
  {{- end }}
{{- end }}
