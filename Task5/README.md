В minikube должны работать NetwokPolicy + должны быть включены CNI plugins
Для этого minikube должен быть запущен 
```shell
minikube start --cni=cilium
```

Для создания тестовых подов и сервисов нужно запустить
```shell
sh create-pods.sh
```


Будут созданы 
```shell

[POD]
pod/admin-front-end-pod created
pod/front-end-pod unchanged
pod/back-end-pod unchanged
pod/blocked-api-pod unchanged
pod/admin-back-end-pod created
[Сервисы]
service/front-end-service unchanged
service/admin-front-end-service created
service/back-end-service unchanged
service/admin-back-end-service created
service/blocked-api-service unchanged
[NetworkPolicies]
networkpolicy.networking.k8s.io/default-deny-egress unchanged
networkpolicy.networking.k8s.io/admin-front-to-back-strict created
networkpolicy.networking.k8s.io/front-to-back-strict unchanged
```

Проверка осуществляется следущим образовм: 
```shell
kubectl exec -it back-end-pod -n sales -- /bin/sh 
# curl blocked-api-service # не работает
# curl front-end-service # работает
# curl admin-front-end-service # не работает
# curl google.com # не работает
```