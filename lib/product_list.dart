import 'dart:convert';

import 'package:appi_applimentationhjjh/product_list_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';




class ProductList extends StatefulWidget {
  const ProductList({super.key});

  @override
  State<ProductList> createState() => _ProductListState();
}

class _ProductListState extends State<ProductList> {

  final Client httpClient = Client();
  ProductListModel productListModel = ProductListModel();
  bool dataLoadingInProgress = false;

  Future<void> getProductListFromApi() async{

    dataLoadingInProgress = true;
    setState(() {});
    Uri uri = Uri.parse('https://crud.teamrabbil.com/api/v1/ReadProduct');
    Response response = await httpClient.get(uri);
    productListModel = ProductListModel.fromJson(jsonDecode(response.body));
    print(productListModel.status);
    print(productListModel.productList?.length ?? 0);
    dataLoadingInProgress = false;
    setState(() {});

}

@override
  void initState() {
    // TODO: implement initState
    super.initState();
    getProductListFromApi();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Product List'),
      ),
      floatingActionButton: FloatingActionButton(onPressed: (){
        Navigator.push(context, MaterialPageRoute(builder: (context) => AddNewProduct()));

      }, child: const Icon(Icons.add),),
      body: RefreshIndicator( onRefresh: () async{
         getProductListFromApi();
      },
        child: dataLoadingInProgress ? const Center(
          child:CircularProgressIndicator() ,

        ) : ListView.builder(
            itemCount: productListModel.productList?.length ?? 0,
            itemBuilder: (context, index){
              return ListTile(
                title: Text(productListModel.productList?[index].productName ?? ' Unknown'),
                subtitle: Text('Quantity: ${productListModel.productList?[index].qty}'),
                trailing: Text('Total: ${productListModel.productList?[index].totalPrice}'),
                leading: Text('${productListModel.productList?[index].unitPrice}/Unit'),
              );

            }),
      )

    );
  }
}
//AddNewProduct

class AddNewProduct extends StatefulWidget {
  const AddNewProduct({super.key});

  @override
  State<AddNewProduct> createState() => _AddNewProductState();
}

class _AddNewProductState extends State<AddNewProduct> {

  final Client httpClient = Client();

  final TextEditingController productNameETController = TextEditingController();
  final TextEditingController productCodeETController = TextEditingController();
  final TextEditingController productQuantityETController = TextEditingController();
  final TextEditingController productTotalPriceETController = TextEditingController();
  final TextEditingController productUnitPriceETController = TextEditingController();
  final TextEditingController productImageETController = TextEditingController();

  Future<void> addNewProductToApi() async{
    print('went');
    Uri uri = Uri.parse('https://crud.teamrabbil.com/api/v1/CreateProduct');
    Response response = await httpClient.post(uri,
        headers: {
      'Content-type' : 'application/json'
        },

      body: jsonEncode({
        "Img" : productImageETController.text,
        "ProductCode" : productCodeETController.text,
        "ProductName" : productNameETController.text,
        "Qty" : productQuantityETController.text,
        "TotalPrice" : productTotalPriceETController.text,
        "UnitPrice" : productUnitPriceETController.text
      })
    );

    final responseJson = jsonDecode(response.body);
    if(responseJson['status'] == 'success'){

      productUnitPriceETController.clear();
      productTotalPriceETController.clear();
      productNameETController.clear();
      productCodeETController.clear();
      productQuantityETController.clear();
      productImageETController.clear();
      
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Product added Successfully')));
    }else{
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product add failed'))

      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add New Product'),
      ),

      body: Padding(padding: const EdgeInsets.all(16.0),
      child: Column(
          children: [
            Column(
              children: [
                TextFormField(
                controller: productNameETController,
                  decoration: InputDecoration(
                    hintText: 'Product Name'
                  ),
      ),

                TextFormField(
                  controller: productCodeETController,
                  decoration: InputDecoration(
                    hintText: 'Product Code'
                  ),
                ),

                TextFormField(
                  controller: productUnitPriceETController,
                  decoration: InputDecoration(
                    hintText: 'Product Unit Price'
                  ),
                ),

                TextFormField(
                  controller: productTotalPriceETController,
                  decoration: InputDecoration(
                      hintText: 'Product Total Price'
                  ),
                ),

                TextFormField(
                  controller: productImageETController,
                  decoration: InputDecoration(
                      hintText: 'Product Image'
                  ),
                ),

               Padding(padding: const EdgeInsets.all(16.0),

               child:  ElevatedButton(onPressed: (){

                 addNewProductToApi();

               }, child: Text('Submit')),
               )

        ],
      )
        ],
      ),
      ),

    );
  }
}
